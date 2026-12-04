# LogFit

**Heterogeneous Dynamic CPU+GPU Task Scheduling in C++**

![CI Status](https://github.com/USER/REPO/actions/workflows/ci.yml/badge.svg)

## The Problem
Static workload partitioning between CPU and GPU leads to significant hardware underutilization when relative execution speeds fluctuate during runtime. `LogFit` addresses this by implementing a dynamic, logarithmic adjustment of block sizes to balance the load between host threads and device queues in real-time.

## Architecture Overview

```mermaid
flowchart LR
    A[Task Queue] --> B{LogFit Scheduler}
    B -->|Dynamic Chunking| C[CPU Threads / TBB]
    B -->|Dynamic Chunking| D[GPU Device / SYCL]
    C --> E[Result Aggregation]
    D --> E
```

## Key Results
| Metric | Value | Source |
| :--- | :--- | :--- |
| Speedup (CPU vs GPU) | [TODO: confirmar dato desde memoria TFG] | TFG.pdf |
| Scaling Efficiency | [TODO: confirmar dato desde memoria TFG] | TFG.pdf |

*Detailed performance graphs and tables are available in the original thesis documentation.*

## Quick Start

### Native Build (Linux)
Requires Intel oneAPI Base Toolkit (dpcpp, TBB, SYCL) installed and environment variables (`TBBROOT`, `CLROOT`, `SYCL_INCLUDE`) configured.

```bash
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j$(nproc)
```

### Docker Build
```bash
docker build -t logfit .
docker run logfit
```

## Relevance to Modern AI Infrastructure
The principles of heterogeneous task scheduling implemented in `LogFit` are directly applicable to the current challenges in hybrid LLM inference. As models grow, partitioning layers and experts between limited VRAM (GPU) and system RAM (CPU) requires the same dynamic load balancing to minimize latency and maximize throughput. See [AI-infra-study](https://github.com/example/AI-infra-study) for related concepts.

## Project Structure
*   `lib/`: Core library implementation (Engines, Schedulers, Bodies).
*   `oneTBB2020/`: Example implementations and benchmarks (Barnes, Triadd).
*   `TFG.pdf`: Original thesis documentation.

## Thesis Reference
This project is the implementation of the research presented in the Bachelor's Thesis (TFG) regarding heterogeneous parallel computing.
