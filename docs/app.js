(() => {
  const TABS = ["overview", "architecture", "benchmarks", "memoria"];

  function activateTab(tabId, updateHash = true) {
    if (!TABS.includes(tabId)) tabId = "overview";
    document.querySelectorAll(".tab-btn").forEach((btn) => {
      const isMatch = btn.dataset.tab === tabId;
      btn.classList.toggle("active", isMatch);
      btn.setAttribute("aria-selected", String(isMatch));
    });
    document.querySelectorAll(".tab-panel").forEach((panel) => {
      panel.classList.toggle("active", panel.id === `tab-${tabId}`);
    });
    if (updateHash && window.location.hash !== `#${tabId}`) {
      history.replaceState(null, "", `#${tabId}`);
    }
    window.scrollTo({ top: 0, behavior: "smooth" });
  }

  document.querySelectorAll("[data-tab-target]").forEach((el) => {
    el.addEventListener("click", (e) => {
      e.preventDefault();
      activateTab(el.dataset.tabTarget);
    });
  });

  document.querySelectorAll(".tab-btn").forEach((btn) => {
    btn.addEventListener("click", () => activateTab(btn.dataset.tab));
  });

  window.addEventListener("hashchange", () => {
    const h = window.location.hash.replace("#", "");
    if (TABS.includes(h)) activateTab(h, false);
  });

  const initial = window.location.hash.replace("#", "");
  activateTab(TABS.includes(initial) ? initial : "overview", false);

  // Code switcher in Architecture tab
  document.querySelectorAll(".switcher").forEach((sw) => {
    const group = sw.dataset.group;
    sw.querySelectorAll(".switch-btn").forEach((btn) => {
      btn.addEventListener("click", () => {
        const target = btn.dataset.choice;
        sw.querySelectorAll(".switch-btn").forEach((b) =>
          b.classList.toggle("active", b === btn)
        );
        document
          .querySelectorAll(`[data-switch-group="${group}"]`)
          .forEach((pane) => {
            pane.style.display =
              pane.dataset.switchChoice === target ? "block" : "none";
          });
      });
    });
  });

  // Jump to chapter inside Memoria iframe
  const memFrame = document.getElementById("memoria-frame");
  document.querySelectorAll("[data-mem-anchor]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const anchor = btn.dataset.memAnchor;
      if (!memFrame) return;
      try {
        const doc = memFrame.contentDocument || memFrame.contentWindow.document;
        const el = doc && doc.getElementById(anchor);
        if (el) {
          el.scrollIntoView({ behavior: "smooth", block: "start" });
          return;
        }
      } catch (_) {
        // Fallback for cross-origin or file:// restrictions
      }
      memFrame.src = `memoria/memoria.html#${anchor}`;
    });
  });

  // Interactive Benchmark Chart (exact thesis data)
  const BENCH_DATASETS = {
    heterogeneous: {
      title: "Heterogeneous Execution Time — GPU + 1..8 CPU Threads (Table 5)",
      subtitle: "Barnes-Hut 100,000 bodies · Intel i7-7700HQ + HD Graphics 630 · Lower is better (ms)",
      xLabels: ["GPU+1C", "GPU+2C", "GPU+3C", "GPU+4C", "GPU+5C", "GPU+6C", "GPU+7C", "GPU+8C"],
      yMin: 1400,
      yMax: 3100,
      unit: "ms",
      series: [
        { name: "oneAPI Graph", color: "#38bdf8", values: [1705.43, 1739.69, 1946.54, 1969.35, 1882.55, 1753.63, 1764.32, 1616.21] },
        { name: "oneAPI Pipeline", color: "#34d399", values: [1725.45, 2058.58, 1972.96, 1897.20, 1993.28, 1870.53, 1815.46, 1815.99] },
        { name: "Pipeline (OpenCL)", color: "#94a3b8", values: [1792.38, 2106.03, 1855.18, 1983.72, 1858.11, 1843.66, 1708.29, 1888.14] },
        { name: "Flow Graph (opencl_node)", color: "#fb7185", values: [1746.04, 2048.18, 2051.83, 1603.59, 1883.63, 1620.09, 1609.92, 2941.32] },
      ],
      note: "At GPU + 8 CPU logical threads, opencl_node active polling causes OS thread oversubscription (spiking to 2,941.32 ms), while oneAPI Graph uses passive blocking wait to achieve the overall best runtime (1,616.21 ms).",
    },
    cpuOnly: {
      title: "CPU-Only Scaling — 1 to 8 Threads Without GPU (Tables 2 & 3)",
      subtitle: "Hyper-Threading saturates gains beyond 4 physical cores · Lower is better (ms)",
      xLabels: ["1C", "2C", "3C", "4C", "5C (HT)", "6C (HT)", "7C (HT)", "8C (HT)"],
      yMin: 2000,
      yMax: 13500,
      unit: "ms",
      series: [
        { name: "oneAPI Graph", color: "#38bdf8", values: [12886.00, 7069.68, 4965.95, 3877.52, 3521.86, 3296.42, 3068.17, 2938.19] },
        { name: "oneAPI Pipeline", color: "#34d399", values: [12929.40, 6944.16, 4826.35, 3762.99, 3370.96, 3088.10, 2855.26, 2726.62] },
        { name: "Pipeline (OpenCL)", color: "#94a3b8", values: [12962.70, 6828.51, 4742.25, 3730.15, 3390.87, 3107.36, 2898.41, 2703.51] },
        { name: "Flow Graph (opencl_node)", color: "#fb7185", values: [12806.00, 7037.04, 4974.42, 3866.06, 3517.46, 3283.39, 3053.14, 2940.53] },
      ],
      note: "All 4 schedulers scale nearly identically from 12.9s (1 core) down to ~2.7–2.9s (8 threads). GPU-only execution (~1,899–2,095 ms, Table 4) beats 8 CPU threads on its own.",
    },
    chunkSizes: {
      title: "Mean GPU Chunk Size Delivered Across 0..8 CPU Threads (Fig. 48 / graficas.xlsx)",
      subtitle: "Shows adaptive LogFit partitioning — notice Flow Graph collapsing to chunk=1 at 8 CPU threads",
      xLabels: ["GPU+0C", "GPU+1C", "GPU+2C", "GPU+3C", "GPU+4C", "GPU+5C", "GPU+6C", "GPU+7C", "GPU+8C"],
      yMin: 0,
      yMax: 48000,
      unit: "iters",
      series: [
        { name: "oneAPI Graph", color: "#38bdf8", values: [44107, 28268, 28724, 29690, 29872, 24005, 20414, 26906, 18236] },
        { name: "oneAPI Pipeline", color: "#34d399", values: [44102, 30989, 35037, 22765, 30560, 22302, 22088, 24395, 31175] },
        { name: "Pipeline (OpenCL)", color: "#94a3b8", values: [44504, 37301, 32390, 28764, 31514, 25358, 23823, 24066, 24487] },
        { name: "Flow Graph (opencl_node)", color: "#fb7185", values: [43901, 37301, 31058, 26593, 25173, 24379, 20579, 19072, 1] },
      ],
      note: "At 8 CPU threads, Flow Graph's opencl_node spinning thread starves GPU chunk requests down to a mean chunk of 1 iteration, forcing CPU workers to absorb nearly the entire loop.",
    },
  };

  const chartHost = document.getElementById("bench-chart-svg");
  const chartTitle = document.getElementById("bench-chart-title");
  const chartSub = document.getElementById("bench-chart-sub");
  const chartNote = document.getElementById("bench-chart-note");
  const chartTooltip = document.getElementById("bench-chart-tooltip");

  function renderChart(key) {
    const ds = BENCH_DATASETS[key];
    if (!ds || !chartHost) return;
    chartTitle.textContent = ds.title;
    chartSub.textContent = ds.subtitle;
    chartNote.textContent = ds.note;

    const W = 820;
    const H = 320;
    const padL = 72;
    const padR = 26;
    const padT = 26;
    const padB = 58;
    const pw = W - padL - padR;
    const ph = H - padT - padB;
    const n = ds.xLabels.length;

    const sx = (i) => padL + (i / (n - 1)) * pw;
    const sy = (v) =>
      padT + ph - ((v - ds.yMin) / (ds.yMax - ds.yMin)) * ph;

    let svg = `<svg viewBox="0 0 ${W} ${H}" width="100%" height="auto" xmlns="http://www.w3.org/2000/svg" style="font-family: 'JetBrains Mono', monospace;">`;

    // Horizontal grid lines
    const steps = 5;
    for (let s = 0; s <= steps; s++) {
      const val = ds.yMin + ((ds.yMax - ds.yMin) * s) / steps;
      const y = sy(val);
      svg += `<line x1="${padL}" y1="${y.toFixed(1)}" x2="${W - padR}" y2="${y.toFixed(1)}" stroke="#1e293b" stroke-width="1"/>`;
      svg += `<text x="${padL - 10}" y="${(y + 4).toFixed(1)}" text-anchor="end" font-size="11" fill="#94a3b8">${Math.round(val).toLocaleString()}</text>`;
    }

    // X-axis labels
    ds.xLabels.forEach((lbl, i) => {
      const x = sx(i);
      svg += `<line x1="${x.toFixed(1)}" y1="${padT}" x2="${x.toFixed(1)}" y2="${padT + ph}" stroke="#131c2e" stroke-width="1"/>`;
      svg += `<text x="${x.toFixed(1)}" y="${H - 30}" text-anchor="middle" font-size="11" fill="#cbd5e1">${lbl}</text>`;
    });

    // Series polylines & interactive dots
    ds.series.forEach((ser) => {
      const pts = ser.values
        .map((v, i) => `${sx(i).toFixed(1)},${sy(v).toFixed(1)}`)
        .join(" ");
      svg += `<polyline fill="none" stroke="${ser.color}" stroke-width="2.6" points="${pts}"/>`;
      ser.values.forEach((v, i) => {
        svg += `<circle cx="${sx(i).toFixed(1)}" cy="${sy(v).toFixed(1)}" r="4.8" fill="${ser.color}" stroke="#090d16" stroke-width="1.5" class="chart-dot" data-series="${ser.name}" data-x="${ds.xLabels[i]}" data-val="${v.toLocaleString()} ${ds.unit}"/>`;
      });
    });

    // Legend
    ds.series.forEach((ser, idx) => {
      const lx = padL + idx * 185;
      svg += `<rect x="${lx}" y="${H - 13}" width="12" height="4" rx="2" fill="${ser.color}"/>`;
      svg += `<text x="${lx + 18}" y="${H - 8}" font-size="11" fill="#e2e8f0">${ser.name}</text>`;
    });

    svg += `</svg>`;
    chartHost.innerHTML = svg;

    chartHost.querySelectorAll(".chart-dot").forEach((dot) => {
      dot.style.cursor = "pointer";
      dot.addEventListener("mouseenter", () => {
        if (chartTooltip) {
          chartTooltip.textContent = `${dot.dataset.series} @ ${dot.dataset.x}: ${dot.dataset.val}`;
        }
      });
    });
  }

  document.querySelectorAll("[data-bench-key]").forEach((btn) => {
    btn.addEventListener("click", () => {
      document
        .querySelectorAll("[data-bench-key]")
        .forEach((b) => b.classList.toggle("active", b === btn));
      renderChart(btn.dataset.benchKey);
    });
  });

  renderChart("heterogeneous");
})();
