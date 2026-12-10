# Heterogeneous `parallel_for` Template in Intel oneAPI & oneTBB (`LogFit`)

> **Technical Monograph & Systems Engineering Portfolio**  
> **Original Thesis:** *Plantilla `parallel_for` heterogénea implementada en Intel oneAPI* (*Intel oneAPI implementation of a heterogeneous `parallel_for` template*)  
> **Author:** Juan Pedro Domínguez Berdún ([@TheUnixRoot](https://github.com/TheUnixRoot)) · **Advisor:** Prof. Rafael Asenjo Plaza  
> **Institution:** E.T.S. de Ingeniería Informática · Department of Computer Architecture · Universidad de Málaga (2021)

---

### Interactive Portfolio & Complete Thesis Formats

| Deliverable | Description | Location |
|---|---|---|
| **GitHub Pages Portfolio (EN)** | Interactive Systems Engineering portfolio with architecture walk-through, C++ snippets, interactive benchmark charts, and embedded Memoria tab | [`docs/index.html`](docs/index.html) · [Live Site](https://theunixroot.github.io/logfit/) |
| **Memoria — Typst Source (ES)** | Complete thesis authored in Typst (`0.15.0`) with dual-target PDF/HTML rules | [`docs/memoria/memoria.typ`](docs/memoria/memoria.typ) |
| **Memoria — HTML Export (ES)** | Standalone semantic HTML compiled directly from Typst | [`docs/memoria/memoria.html`](docs/memoria/memoria.html) |
| **Memoria — Markdown Export (ES)** | Clean GitHub-Flavored Markdown export of the entire thesis | [`docs/memoria/memoria.md`](docs/memoria/memoria.md) |
| **Memoria — PDF Build (ES)** | Typeset PDF compiled from Typst (plus original archival PDF in root) | [`docs/memoria/memoria.pdf`](docs/memoria/memoria.pdf) |

---

## Executive Summary

Modern processors integrate multi-core CPUs alongside GPUs on the same die (APUs / SoCs), yet exploiting both compute units simultaneously for **irregular parallel loops** remains non-trivial. Static partitioning fails when per-iteration cost varies dynamically, and low-level OpenCL orchestration imposes heavy boilerplate on application developers.

This project re-architects the **Heterogeneous `parallel_for`** template built around the **LogFit** (*Logarithmic Fitting*) adaptive partitioning algorithm, evolving it from a tightly coupled `tbb::pipeline` + OpenCL prototype into a modular, zero-cost C++17 runtime supporting **four interchangeable schedulers**:

1. **`PipelineScheduler`** — Refactored `tbb::pipeline` + OpenCL baseline.
2. **`GraphScheduler`** — `oneTBB 2020` `tbb::flow::graph` using `tbb::flow::opencl_node` and compile-time variadic tuple unrolling.
3. **`OneApiScheduler`** — Single-source **Intel oneAPI / DPC++ (SYCL)** over `tbb::flow::graph` with Unified Shared Memory (USM).
4. **`OnePipelineScheduler`** — Single-source **Intel oneAPI / DPC++ (SYCL)** over `tbb::pipeline` with USM.

### Key Engineering Outcomes

- **8.02× Speedup over 1-Core Baseline:** `OneApiScheduler` reaches **`1,616.21 ms`** (GPU + 8 CPU threads) on 100,000-body Barnes-Hut vs **`12,962.70 ms`** single-core baseline.
- **-43.9% Halstead Programming Effort & -51.3% Cyclomatic Complexity:** User code drops from `5,704,702` effort / `117` CC (original Pipeline) to `3,201,406` effort / `57` CC (`oneAPI Graph`) via single-source SYCL USM (`C3MS`).
- **-61.4% Runtime Library Maintenance Effort:** Decoupling `IScheduler`, `IEngine`, and `IBody` behind SFINAE factories cuts library Halstead effort from `10,948,225` (`262` CC) to `4,225,463` (`162` CC).
- **Concurrency Root-Cause Discovery:** Isolated why `opencl_node` collapses at 8 logical CPU threads (`2,941.32 ms`, mean GPU chunk = `1` iteration) due to **active-wait polling oversubscription**, whereas DPC++ `gpu_queue.wait()` performs a **passive blocking wait**.

---

## 1. Adaptive Partitioning: `LogFitEngine`

`LogFitEngine` ([`lib/include/engine/LogFitEngine.h`](lib/include/engine/LogFitEngine.h), [`lib/lib/Implementations/Engines/LogFitEngine.cpp`](lib/lib/Implementations/Engines/LogFitEngine.cpp)) dynamically sizes GPU and CPU iteration chunks without prior offline profiling:

```mermaid
stateDiagram-v2
    [*] --> EXPLORATION
    EXPLORATION --> EXPLORATION: "Double GPU chunk (2x), skip 1st H2D sample"
    EXPLORATION --> ELBOW: "Slope < GPUSLOPE (0.005)"
    ELBOW --> EXPLORATION: "Re-verification fails"
    ELBOW --> STABLE: "3 points confirm elbow"
    STABLE --> STABLE: "Fit f(x) = a·ln(x) + b, Second-Chance >= 0.9x"
    STABLE --> FINAL: "Remaining < CHKTHRESHOLD (10%)"
    FINAL --> [*]
```

```cpp
// lib/include/engine/LogFitEngine.h
#define H2D            // Exclude first sample to avoid cold Host-to-Device skew
#define SLOPE          // Detect throughput knee via slope of last two samples
#define SECONDCHANCE   // Hysteresis retry if GPU throughput dips (< 0.9x)

class LogFitEngine : public IEngine {
    enum { EXPLORATION, ELBOW, STABLE } stage;
    enum { NORMAL, SCAN, CONSOLIDATE } logFitMode;
    float CPUTh, GPUTh;
    unsigned int nextGPUChk, nextCPUChk;
public:
    void recordCPUTh(unsigned int chunk, float time) override;
    void recordGPUTh(unsigned int chunk, float time) override;
    unsigned int getCPUChunk(unsigned int begin, unsigned int end) override;
    unsigned int getGPUChunk(unsigned int begin, unsigned int end) override;
};
```

---

## 2. Modular Architecture & Compile-Time Safety

To eliminate runtime type-mismatch errors across scheduler backends, `HelperFactories::SchedulerFactory` ([`lib/include/scheduler/SchedulerFactory.h`](lib/include/scheduler/SchedulerFactory.h)) uses **SFINAE (`std::enable_if`)** and custom trait detection (`is_graph_body<TBody>()` in [`IGraphBody.h`](lib/include/body/IGraphBody.h)):

```cpp
// lib/include/scheduler/SchedulerFactory.h
template<typename TScheduler, typename TEngine, typename TBody, typename ...Args>
static inline typename std::enable_if<
    std::is_same<TScheduler, GraphScheduler<TEngine, TBody, Args...>>::value &&
    is_graph_body<TBody>(), TScheduler *>::type
getInstance(Params p, TBody *body) {
    auto engine{HelperFactories::EngineFactory::getInstance<TEngine>(p.numcpus, p.numgpus, 1, 1)};
    return new GraphScheduler<TEngine, TBody, Args...>(p, *body, *engine);
}

template<typename TScheduler, typename TEngine, typename TBody, typename ...Args>
static inline typename std::enable_if<
    std::is_same<TScheduler, OneApiScheduler<TEngine, TBody>>::value &&
    std::is_base_of<IOneApiBody, TBody>::value, TScheduler *>::type
getInstance(Params p, TBody *body) {
    auto engine{HelperFactories::EngineFactory::getInstance<TEngine>(p.numcpus, p.numgpus, 1, 1)};
    return new OneApiScheduler<TEngine, TBody>(p, *body, *engine);
}
```

---

## 3. `GraphScheduler` (`oneTBB` Flow Graph + `opencl_node`)

`GraphScheduler` ([`lib/lib/Implementations/Schedulers/GraphScheduler.cpp`](lib/lib/Implementations/Schedulers/GraphScheduler.cpp)) models CPU+GPU execution as a **4-node cyclic directed graph**:

```mermaid
flowchart LR
    S["processorSelectorNode (flow::serial / LogFit)"] -. "try_put(indexes)" .-> C["cpuNode (flow::unlimited)"]
    S -. "dataStructures::try_put(tuple)" .-> G["gpuNode (opencl_node)"]
    G -- "output_port<0> (t_index)" --> R["gpuCallbackReceiver (recordGPUTh)"]
    C -- "CPU token" --> S
    R -- "GPU token" --> S
```

Because `tbb::flow::opencl_node` requires pushing each tuple argument into its compile-time `input_port<I>` (and C++11 tuples cannot be indexed dynamically), [`lib/lib/Helpers/Graph/DataStructures.cpp`](lib/lib/Helpers/Graph/DataStructures.cpp) provides:
1. **Recursive compile-time tuple unrolling (`dataStructures::try_put`)** so user code never touches `tbb::flow` internals.
2. **Device caching (`GpuDeviceSelector`)** so `CL_DEVICE_TYPE_GPU` is discovered once rather than per chunk.
3. **Black-box timing via `gpuCallbackReceiver`**, wired to `output_port<0>(gpuNode)` (reserved for `t_index`) to measure exact GPU kernel duration.

```cpp
// lib/lib/Helpers/Graph/DataStructures.cpp
template<std::size_t I = 0, typename ...Tg>
inline typename std::enable_if<I == sizeof...(Tg), void>::type
try_put(tbb::flow::opencl_node<tbb::flow::tuple<Tg...>> *node,
        tbb::flow::tuple<Tg...> &args) {}

template<std::size_t I = 0, typename ...Tg>
inline typename std::enable_if<I < sizeof...(Tg), void>::type
try_put(tbb::flow::opencl_node<tbb::flow::tuple<Tg...>> *node,
        tbb::flow::tuple<Tg...> &args) {
    auto t = tbb::flow::get<I>(args);
    tbb::flow::interface11::input_port<I>(*node).try_put(t);
    try_put<I + 1, Tg...>(node, args);
}
```

---

## 4. `OneApiScheduler` & `OnePipelineScheduler` (SYCL / DPC++ USM)

Migrating to **Intel oneAPI (DPC++ / SYCL)** eliminates external `.cl` kernel files, `opencl_buffer` duplication, tuple unrolling, and `gpuCallbackReceiver`. Both [`OneApiScheduler.cpp`](lib/lib/Implementations/Schedulers/OneApiScheduler.cpp) (3-node graph) and [`OnePipelineScheduler.cpp`](lib/lib/Implementations/Schedulers/OnePipelineScheduler.cpp) (2-stage pipeline) share the exact same single-source `IOneApiBody` implementation backed by `sycl::malloc_shared` USM pointers:

```cpp
// oneTBB2020/source/cpp/Implementations/Bodies/TriaddOneApiBody.h
void OperatorCPU(int begin, int end) {
    for (int i = begin; i < end; i++) Chost[i] = A[i] + B[i];
}

void OperatorGPU(int begin, int end) {
    using namespace cl::sycl;
    size_t range_size = end - begin;
    auto C = this->Cdevice, A = this->A, B = this->B;
    gpu_queue.submit([&](handler &handler) {
        handler.parallel_for(range<1>{range_size}, id<1>(begin), [=](id<1> idx) {
            if (idx >= end) return;
            C[idx] = A[idx] + B[idx];
        });
    });
    gpu_queue.wait();
}
```

```cpp
// oneTBB2020/source/cpp/mainTriaddOneApiGraph.cpp
using MySchedulerType = OneApiScheduler<LogFitEngine, TriaddOneApiBody>;

auto logFitScheduler{HelperFactories::SchedulerFactory::getInstance<
    MySchedulerType, LogFitEngine, TriaddOneApiBody, std::vector<double>
>(p, new TriaddOneApiBody())};

logFitScheduler->startTimeAndEnergy();
logFitScheduler->StartParallelExecution();
logFitScheduler->endTimeAndEnergy();
```

---

## 5. Experimental Benchmarks & Concurrency Diagnosis

**Testbed:** Intel Core i7-7700HQ (4 physical cores / 8 logical threads via Hyper-Threading) + integrated Intel HD Graphics 630 (24 execution units), running **Barnes-Hut N-Body (100,000 bodies)** across 5 runs per configuration.

### Minimum Heterogeneous Execution Time (ms, Table 5)

| Configuration | Pipeline | Flow Graph (`opencl_node`) | `oneAPI Graph` | `oneAPI Pipeline` |
|---|---:|---:|---:|---:|
| GPU only | 2,094.98 | 1,911.60 | 1,969.32 | **1,899.46** |
| GPU + 1 CPU | 1,792.38 | 1,746.04 | **1,705.43** | 1,725.45 |
| GPU + 2 CPU | 2,106.03 | 2,048.18 | **1,739.69** | 2,058.58 |
| GPU + 3 CPU | **1,855.18** | 2,051.83 | 1,946.54 | 1,972.96 |
| GPU + 4 CPU | 1,983.72 | **1,603.59** | 1,969.35 | 1,897.20 |
| GPU + 5 CPU | **1,858.11** | 1,883.63 | 1,882.55 | 1,993.28 |
| GPU + 6 CPU | 1,843.66 | **1,620.09** | 1,753.63 | 1,870.53 |
| GPU + 7 CPU | 1,708.29 | **1,609.92** | 1,764.32 | 1,815.46 |
| **GPU + 8 CPU (HT)** | 1,888.14 | **2,941.32** ⚠️ | **1,616.21** 🏆 | 1,815.99 |

> **Root-Cause Analysis (Active Polling vs Passive Blocking):** At 8 logical CPU threads, `Flow Graph` (`opencl_node`) suffers a sharp regression to `2,941.32 ms` while its mean delivered GPU chunk drops to `1` iteration. Its underlying OpenCL task thread busy-waits (spins), effectively consuming a logical core and causing OS thread oversubscription across the 8 CPU workers. `OneApiScheduler` eliminates this bottleneck via passive blocking (`gpu_queue.wait()`), achieving the fastest overall time (`1,616.21 ms`).

### Programmability & Maintainability (`C3MS`, Tables 6 & 7)

| Codebase Target | Halstead Programming Effort | Cyclomatic Complexity |
|---|---:|---:|
| Original `Pipeline` (unmodified) | 5,704,702 | 117 |
| Refactored `Pipeline` | 3,647,966 | 72 |
| `Flow Graph` (`opencl_node`) | 3,498,900 | 64 |
| `oneAPI Pipeline` (SYCL USM) | 3,592,930 | **56** |
| **`oneAPI Graph` (SYCL USM)** | **3,201,406** (-43.9%) | 57 (-51.3%) |
| Original Library (unmodified) | 10,948,225 | 262 |
| **Refactored Library (`include` + `lib`)** | **4,225,463** (-61.4%) | **162** (-38.2%) |

---

## 6. Repository Structure & Build

```text
.
├── lib/                        # Modular C++17 heterogeneous_parallel_for shared library
│   ├── include/                # Public headers: body/, engine/, scheduler/, utils/
│   └── lib/                    # Interfaces, LogFitEngine, Graph/OneApi/Pipeline schedulers
├── oneTBB2020/                 # Benchmark & sample executables (Triadd & Barnes-Hut)
│   ├── source/cpp/             # main*.cpp entrypoints, Bodies, DataStructures, Tests
│   └── source/cl/              # OpenCL kernels (kernel.cl, triaddPipelineSample.cl)
├── docs/                       # GitHub Pages Systems Portfolio (EN) & Memoria exports
│   ├── index.html              # Tabbed Portfolio + Memoria viewer
│   ├── assets/diagrams/        # Vector SVG architecture & benchmark charts
│   └── memoria/                # memoria.typ, memoria.html, memoria.md, memoria.pdf
├── scripts/export_memoria.py   # Reproducible Typst -> HTML/PDF/Markdown build script
└── .github/workflows/pages.yml # Automated GitHub Pages deployment from docs/
```

### Building the Library & Benchmarks

Requires **Intel oneAPI DPC++ (`dpcpp`)**, **oneTBB** (`$TBBROOT`), and **OpenCL SDK**:

```bash
# 1. Build lib/ (shared library heterogeneous_parallel_for)
mkdir -p lib/build && cd lib/build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)

# 2. Build benchmarks (oneTBB2020/)
mkdir -p ../../oneTBB2020/build && cd ../../oneTBB2020/build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)
```

### Re-exporting the Thesis (Typst → HTML, PDF, Markdown)

Requires **Typst ≥ 0.15** and **Python 3**:

```bash
python scripts/export_memoria.py
```
