(() => {
  "use strict";

  // -------------------------------------------------------------------------
  // 1. Theme Sync (matches portfolio-theme localStorage key)
  // -------------------------------------------------------------------------
  const themeBtn = document.querySelector("[data-theme-toggle]");
  const memFrame = document.getElementById("memoria-frame");

  function syncIframeTheme() {
    if (!memFrame) return;
    try {
      const doc = memFrame.contentDocument || memFrame.contentWindow.document;
      if (doc && doc.documentElement) {
        const theme = document.documentElement.getAttribute("data-theme") || "light";
        doc.documentElement.setAttribute("data-theme", theme);
      }
    } catch (_) {}
  }

  function syncThemeBtn() {
    if (!themeBtn) return;
    const isDark = document.documentElement.getAttribute("data-theme") === "dark";
    themeBtn.textContent = isDark ? "Light" : "Dark";
    themeBtn.setAttribute("aria-pressed", isDark ? "true" : "false");
    themeBtn.setAttribute("title", isDark ? "Switch to light mode" : "Switch to dark mode");
    syncIframeTheme();
  }

  if (memFrame) {
    memFrame.addEventListener("load", syncIframeTheme);
  }

  if (themeBtn) {
    syncThemeBtn();
    themeBtn.addEventListener("click", () => {
      const next = document.documentElement.getAttribute("data-theme") === "dark" ? "light" : "dark";
      document.documentElement.setAttribute("data-theme", next);
      try { localStorage.setItem("portfolio-theme", next); } catch (_) {}
      syncThemeBtn();
      renderChart(currentBenchKey);
      drawStudio();
    });
  }

  // -------------------------------------------------------------------------
  // 2. Tab Routing
  // -------------------------------------------------------------------------
  const TABS = ["overview", "architecture", "benchmarks", "memoria"];

  function activateTab(tabId, updateHash = true) {
    if (!TABS.includes(tabId)) tabId = "overview";
    document.querySelectorAll(".nav-links [data-tab]").forEach((btn) => {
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
    if (tabId === "benchmarks") renderChart(currentBenchKey);
    if (tabId === "overview") drawStudio();
    window.scrollTo({ top: 0, behavior: "smooth" });
  }

  document.querySelectorAll(".nav-links [data-tab]").forEach((btn) => {
    btn.addEventListener("click", () => activateTab(btn.dataset.tab));
  });

  document.querySelectorAll("[data-tab-target]").forEach((el) => {
    el.addEventListener("click", (e) => {
      e.preventDefault();
      activateTab(el.dataset.tabTarget);
    });
  });

  window.addEventListener("hashchange", () => {
    const h = window.location.hash.replace("#", "");
    if (TABS.includes(h)) activateTab(h, false);
  });

  // -------------------------------------------------------------------------
  // 3. Code Switcher
  // -------------------------------------------------------------------------
  document.querySelectorAll(".switcher[data-group]").forEach((sw) => {
    const group = sw.dataset.group;
    sw.querySelectorAll(".switch-btn").forEach((btn) => {
      btn.addEventListener("click", () => {
        const target = btn.dataset.choice;
        sw.querySelectorAll(".switch-btn").forEach((b) => b.classList.toggle("active", b === btn));
        document.querySelectorAll(`[data-switch-group="${group}"]`).forEach((pane) => {
          pane.style.display = pane.dataset.switchChoice === target ? "block" : "none";
        });
      });
    });
  });

  // -------------------------------------------------------------------------
  // 4. Memoria Chapter Jump Links
  // -------------------------------------------------------------------------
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
      } catch (_) {}
      memFrame.src = `memoria/memoria.html#${anchor}`;
    });
  });

  // -------------------------------------------------------------------------
  // 5. Interactive LogFit Studio Canvas (matches portfolio's anim-studio)
  // -------------------------------------------------------------------------
  const STUDIO_STAGES = [
    {
      label: "01 · Exploration Phase (Doubling GPU Chunks)",
      stage: "EXPLORATION",
      chunk: "2× Doubling",
      wait: "Async Token",
      time: "Warmup",
      caption: "LogFit skips the first cold Host-to-Device sample (#define H2D) and doubles GPU chunk sizes until throughput slope flattens below GPUSLOPE (0.005).",
      gpuRatio: 0.35,
      cpuLoad: [0.55, 0.55, 0.5, 0.5, 0.35, 0.35, 0.3, 0.3],
      polling: false,
    },
    {
      label: "02 · Elbow Verification (3-Point Confirmation)",
      stage: "ELBOW",
      chunk: "Re-verify 3 pts",
      wait: "Async Token",
      time: "Knee Found",
      caption: "When slope drops below 0.005, LogFit re-measures the previous 3 chunk sizes to avoid locking onto transient OS noise.",
      gpuRatio: 0.62,
      cpuLoad: [0.7, 0.7, 0.65, 0.65, 0.45, 0.45, 0.4, 0.4],
      polling: false,
    },
    {
      label: "03 · Stable Phase (Logarithmic Regression f(x) = a·ln(x) + b)",
      stage: "STABLE",
      chunk: "a_new / Ref",
      wait: "Dynamic Split",
      time: "~1,705 ms",
      caption: "Fits f(x) = a·ln(x) + b across 4 equidistant samples and adjusts CPU/GPU chunk ratio with Second-Chance hysteresis (0.9× threshold).",
      gpuRatio: 0.78,
      cpuLoad: [0.82, 0.82, 0.8, 0.78, 0.55, 0.52, 0.48, 0.45],
      polling: false,
    },
    {
      label: "04 · Flow Graph opencl_node (Active Polling @ 8 Threads)",
      stage: "OVERSUBSCRIBED",
      chunk: "Collapses to 1",
      wait: "Spinning Poll",
      time: "2,941.32 ms",
      caption: "At 8 Hyper-Threaded workers, opencl_node spins on a logical core while waiting for OpenCL completion, starving GPU chunk requests down to 1 iteration.",
      gpuRatio: 0.06,
      cpuLoad: [0.98, 0.98, 0.97, 0.96, 0.96, 0.95, 0.95, 1.0],
      polling: true,
    },
    {
      label: "05 · oneAPI Graph + USM (Passive Blocking gpu_queue.wait())",
      stage: "STABLE (USM)",
      chunk: "18,236 mean",
      wait: "Passive Block",
      time: "1,616.21 ms",
      caption: "OneApiScheduler submits SYCL lambdas over shared USM pointers and sleeps passively on gpu_queue.wait(), achieving peak throughput at 8 CPU + GPU.",
      gpuRatio: 0.86,
      cpuLoad: [0.88, 0.88, 0.86, 0.85, 0.62, 0.60, 0.58, 0.56],
      polling: false,
    },
    {
      label: "06 · Final Phase (Tail Balance < CHKTHRESHOLD 10%)",
      stage: "FINAL TAIL",
      chunk: "Min Finish",
      wait: "Barrier Sync",
      time: "8.02× Speedup",
      caption: "Remaining iterations under 10% are routed to whichever device combination minimizes total completion time.",
      gpuRatio: 0.50,
      cpuLoad: [0.45, 0.42, 0.4, 0.38, 0.25, 0.22, 0.2, 0.18],
      polling: false,
    },
  ];

  const studioEl = document.getElementById("logfit-studio");
  const canvas = document.getElementById("logfit-canvas");
  let studioIdx = 0;
  let studioPlaying = true;
  let studioTick = 0;
  let studioLast = performance.now();

  function getCanvasColors() {
    const isDark = document.documentElement.getAttribute("data-theme") === "dark";
    return {
      bg: isDark ? "#0d121d" : "#f9f8f4",
      surface: isDark ? "#151c2c" : "#f0eee8",
      border: isDark ? "#263147" : "#dcd8ce",
      ink: isDark ? "#e6e8ec" : "#1f2430",
      muted: isDark ? "#9aa3b2" : "#5e6573",
      accent: isDark ? "#7aa8ff" : "#2447a6",
      ok: isDark ? "#34d399" : "#15803d",
      warn: isDark ? "#fb7185" : "#be123c",
    };
  }

  function updateStudioUI() {
    if (!studioEl) return;
    const st = STUDIO_STAGES[studioIdx];
    studioEl.querySelector("[data-studio-label]").textContent = st.label;
    studioEl.querySelector("[data-smetric='stage']").textContent = st.stage;
    studioEl.querySelector("[data-smetric='chunk']").textContent = st.chunk;
    studioEl.querySelector("[data-smetric='wait']").textContent = st.wait;
    studioEl.querySelector("[data-smetric='time']").textContent = st.time;
    studioEl.querySelector("[data-studio-caption]").textContent = st.caption;
    studioEl.querySelectorAll("[data-studio-step]").forEach((btn, i) => {
      btn.classList.toggle("is-active", i === studioIdx);
      btn.classList.toggle("is-done", i < studioIdx);
    });
  }

  function drawStudio() {
    if (!canvas) return;
    const dpr = window.devicePixelRatio || 1;
    const w = canvas.parentElement.clientWidth || 860;
    const isMobile = w < 640;
    const h = isMobile ? 412 : 242;
    if (canvas.width !== Math.floor(w * dpr) || canvas.height !== Math.floor(h * dpr)) {
      canvas.width = Math.floor(w * dpr);
      canvas.height = Math.floor(h * dpr);
      canvas.style.height = `${h}px`;
    }
    const ctx = canvas.getContext("2d");
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    const c = getCanvasColors();
    const st = STUDIO_STAGES[studioIdx];

    ctx.fillStyle = c.bg;
    ctx.fillRect(0, 0, w, h);
    ctx.textBaseline = "alphabetic";
    ctx.textAlign = "left";

    function drawCpuBlock(x0, y0, blockW) {
      ctx.fillStyle = c.muted;
      ctx.font = "600 11px 'IBM Plex Mono', monospace";
      ctx.fillText("CPU WORKERS (4C / 8T HT)", x0, y0 + 12);

      for (let i = 0; i < 8; i++) {
        const y = y0 + 24 + i * 22;
        ctx.fillStyle = c.ink;
        ctx.font = "500 11px 'IBM Plex Mono', monospace";
        ctx.textAlign = "left";
        ctx.fillText(`T${i}`, x0, y + 11);

        const barX = x0 + 26;
        const barW = Math.max(80, blockW - 28);
        ctx.fillStyle = c.surface;
        ctx.strokeStyle = c.border;
        ctx.lineWidth = 1;
        ctx.fillRect(barX, y, barW, 14);
        ctx.strokeRect(barX, y, barW, 14);

        const pulse = 0.05 * Math.sin(studioTick * 3.2 + i * 0.8);
        const fillRatio = Math.max(0.08, Math.min(1, st.cpuLoad[i] + pulse));
        const isPollingThread = st.polling && i === 7;
        ctx.fillStyle = isPollingThread ? c.warn : c.accent;
        ctx.fillRect(barX + 1, y + 1, (barW - 2) * fillRatio, 12);

        if (isPollingThread) {
          ctx.fillStyle = "#ffffff";
          ctx.font = "600 10px 'IBM Plex Mono', monospace";
          ctx.textAlign = "right";
          ctx.fillText("SPIN POLL!", barX + barW - 6, y + 10.5);
          ctx.textAlign = "left";
        }
      }
    }

    function drawGpuBlock(x0, y0, blockW) {
      ctx.fillStyle = c.muted;
      ctx.font = "600 11px 'IBM Plex Mono', monospace";
      ctx.textAlign = "left";
      ctx.fillText("INTEL HD 630 (24 EUs · USM / OCL)", x0, y0 + 12);

      const cols = 6;
      const rows = 4;
      const gap = isMobile ? 5 : 6;
      const cellW = Math.floor((blockW - (cols - 1) * gap) / cols);
      const cellH = isMobile ? 30 : 35;
      const activeEUs = Math.round(st.gpuRatio * 24);

      for (let r = 0; r < rows; r++) {
        for (let col = 0; col < cols; col++) {
          const idx = r * cols + col;
          const x = x0 + col * (cellW + gap);
          const y = y0 + 24 + r * (cellH + gap);
          const active = idx < activeEUs;

          ctx.fillStyle = active ? (st.polling ? c.warn : c.ok) : c.surface;
          ctx.globalAlpha = active ? 0.82 + 0.14 * Math.sin(studioTick * 3 + idx) : 1;
          ctx.fillRect(x, y, cellW, cellH);
          ctx.globalAlpha = 1;

          ctx.strokeStyle = c.border;
          ctx.lineWidth = 1;
          ctx.strokeRect(x, y, cellW, cellH);

          ctx.fillStyle = active ? "#ffffff" : c.muted;
          ctx.font = `600 ${cellW < 42 ? 9 : 10}px 'IBM Plex Mono', monospace`;
          ctx.textAlign = "center";
          ctx.textBaseline = "middle";
          ctx.fillText(`EU${idx + 1}`, x + cellW / 2, y + cellH / 2 + 0.5);
        }
      }
      ctx.textAlign = "left";
      ctx.textBaseline = "alphabetic";
    }

    if (isMobile) {
      const pad = 14;
      const blockW = w - pad * 2;
      drawCpuBlock(pad, 12, blockW);

      // Middle connector row
      const midY = 224;
      ctx.strokeStyle = st.polling ? c.warn : c.accent;
      ctx.lineWidth = 1.6;
      ctx.beginPath();
      ctx.moveTo(pad, midY);
      ctx.lineTo(w - pad, midY);
      ctx.stroke();

      const t = (studioTick * 0.65) % 1;
      const dotX = pad + 8 + t * (blockW - 16);
      ctx.fillStyle = st.polling ? c.warn : c.ok;
      ctx.beginPath();
      ctx.arc(dotX, midY, 4.5, 0, Math.PI * 2);
      ctx.fill();

      ctx.fillStyle = c.bg;
      ctx.fillRect(w / 2 - 58, midY - 10, 116, 20);
      ctx.fillStyle = c.muted;
      ctx.font = "600 10px 'IBM Plex Mono', monospace";
      ctx.textAlign = "center";
      ctx.textBaseline = "middle";
      ctx.fillText("LogFit Token", w / 2, midY);
      ctx.textBaseline = "alphabetic";
      ctx.textAlign = "left";

      drawGpuBlock(pad, 242, blockW);
    } else {
      const pad = 18;
      const gapCenter = 96;
      const colW = Math.floor((w - pad * 2 - gapCenter) / 2);
      const rightX = w - pad - colW;
      drawCpuBlock(pad, 14, colW);
      drawGpuBlock(rightX, 14, colW);

      // Center connector between columns
      const xStart = pad + colW + 10;
      const xEnd = rightX - 10;
      const cy = 124;
      ctx.strokeStyle = st.polling ? c.warn : c.accent;
      ctx.lineWidth = 1.8;
      ctx.beginPath();
      ctx.moveTo(xStart, cy);
      ctx.lineTo(xEnd, cy);
      ctx.stroke();

      const t = (studioTick * 0.65) % 1;
      const dotX = xStart + t * (xEnd - xStart);
      ctx.fillStyle = st.polling ? c.warn : c.ok;
      ctx.beginPath();
      ctx.arc(dotX, cy, 4.5, 0, Math.PI * 2);
      ctx.fill();

      ctx.fillStyle = c.muted;
      ctx.font = "600 10px 'IBM Plex Mono', monospace";
      ctx.textAlign = "center";
      ctx.fillText("LogFit", (xStart + xEnd) / 2, cy - 20);
      ctx.fillText("Token", (xStart + xEnd) / 2, cy - 9);
      ctx.textAlign = "left";
    }
  }

  function stepStudio(now) {
    const dt = Math.min(0.1, (now - studioLast) / 1000);
    studioLast = now;
    if (studioPlaying) {
      studioTick += dt;
      if (studioTick >= 4.2) {
        studioTick = 0;
        studioIdx = (studioIdx + 1) % STUDIO_STAGES.length;
        updateStudioUI();
      }
    }
    if (document.getElementById("tab-overview").classList.contains("active")) {
      drawStudio();
    }
    requestAnimationFrame(stepStudio);
  }

  if (studioEl) {
    studioEl.querySelectorAll("[data-studio-step]").forEach((btn) => {
      btn.addEventListener("click", () => {
        studioIdx = Number(btn.dataset.studioStep);
        studioTick = 0;
        updateStudioUI();
        drawStudio();
      });
    });
    const playBtn = studioEl.querySelector("[data-studio-toggle]");
    if (playBtn) {
      playBtn.addEventListener("click", () => {
        studioPlaying = !studioPlaying;
        playBtn.textContent = studioPlaying ? "Pause" : "Play";
        playBtn.setAttribute("aria-pressed", String(studioPlaying));
      });
    }
    updateStudioUI();
    window.addEventListener("resize", drawStudio);
    requestAnimationFrame(stepStudio);
  }

  // -------------------------------------------------------------------------
  // 6. Interactive Benchmark Chart (Theme-aware OKLCH editorial colors)
  // -------------------------------------------------------------------------
  const BENCH_DATASETS = {
    heterogeneous: {
      title: "Heterogeneous Execution Time — GPU + 1..8 CPU Threads (Table 5)",
      subtitle: "Barnes-Hut 100,000 bodies · Intel i7-7700HQ + HD Graphics 630 · Lower is better (ms)",
      xLabels: ["GPU+1C", "GPU+2C", "GPU+3C", "GPU+4C", "GPU+5C", "GPU+6C", "GPU+7C", "GPU+8C"],
      yMin: 1400,
      yMax: 3100,
      unit: "ms",
      series: [
        { name: "oneAPI Graph", colorLight: "#1d4ed8", colorDark: "#7aa8ff", values: [1705.43, 1739.69, 1946.54, 1969.35, 1882.55, 1753.63, 1764.32, 1616.21] },
        { name: "oneAPI Pipeline", colorLight: "#15803d", colorDark: "#34d399", values: [1725.45, 2058.58, 1972.96, 1897.20, 1993.28, 1870.53, 1815.46, 1815.99] },
        { name: "Pipeline (OpenCL)", colorLight: "#64748b", colorDark: "#94a3b8", values: [1792.38, 2106.03, 1855.18, 1983.72, 1858.11, 1843.66, 1708.29, 1888.14] },
        { name: "Flow Graph (opencl_node)", colorLight: "#be123c", colorDark: "#fb7185", values: [1746.04, 2048.18, 2051.83, 1603.59, 1883.63, 1620.09, 1609.92, 2941.32] },
      ],
      note: "At 8 logical CPU threads, opencl_node active polling causes OS thread oversubscription (spiking to 2,941.32 ms), while oneAPI Graph uses passive blocking wait to hit 1,616.21 ms.",
    },
    cpuOnly: {
      title: "CPU-Only Scaling — 1 to 8 Threads Without GPU (Tables 2 & 3)",
      subtitle: "Hyper-Threading saturates gains beyond 4 physical cores · Lower is better (ms)",
      xLabels: ["1C", "2C", "3C", "4C", "5C (HT)", "6C (HT)", "7C (HT)", "8C (HT)"],
      yMin: 2000,
      yMax: 13500,
      unit: "ms",
      series: [
        { name: "oneAPI Graph", colorLight: "#1d4ed8", colorDark: "#7aa8ff", values: [12886.00, 7069.68, 4965.95, 3877.52, 3521.86, 3296.42, 3068.17, 2938.19] },
        { name: "oneAPI Pipeline", colorLight: "#15803d", colorDark: "#34d399", values: [12929.40, 6944.16, 4826.35, 3762.99, 3370.96, 3088.10, 2855.26, 2726.62] },
        { name: "Pipeline (OpenCL)", colorLight: "#64748b", colorDark: "#94a3b8", values: [12962.70, 6828.51, 4742.25, 3730.15, 3390.87, 3107.36, 2898.41, 2703.51] },
        { name: "Flow Graph (opencl_node)", colorLight: "#be123c", colorDark: "#fb7185", values: [12806.00, 7037.04, 4974.42, 3866.06, 3517.46, 3283.39, 3053.14, 2940.53] },
      ],
      note: "All 4 schedulers scale similarly from ~12.9s (1 core) down to ~2.7–2.9s (8 threads). GPU-only execution (1,899–2,095 ms, Table 4) outperforms 8 CPU threads alone.",
    },
    chunkSizes: {
      title: "Mean GPU Chunk Size Delivered Across 0..8 CPU Threads (Fig. 48 / graficas.xlsx)",
      subtitle: "Notice Flow Graph collapsing to chunk=1 at 8 CPU threads due to polling contention",
      xLabels: ["GPU+0C", "GPU+1C", "GPU+2C", "GPU+3C", "GPU+4C", "GPU+5C", "GPU+6C", "GPU+7C", "GPU+8C"],
      yMin: 0,
      yMax: 48000,
      unit: "iters",
      series: [
        { name: "oneAPI Graph", colorLight: "#1d4ed8", colorDark: "#7aa8ff", values: [44107, 28268, 28724, 29690, 29872, 24005, 20414, 26906, 18236] },
        { name: "oneAPI Pipeline", colorLight: "#15803d", colorDark: "#34d399", values: [44102, 30989, 35037, 22765, 30560, 22302, 22088, 24395, 31175] },
        { name: "Pipeline (OpenCL)", colorLight: "#64748b", colorDark: "#94a3b8", values: [44504, 37301, 32390, 28764, 31514, 25358, 23823, 24066, 24487] },
        { name: "Flow Graph (opencl_node)", colorLight: "#be123c", colorDark: "#fb7185", values: [43901, 37301, 31058, 26593, 25173, 24379, 20579, 19072, 1] },
      ],
      note: "At 8 CPU threads, Flow Graph's spinning opencl_node thread starves GPU chunk requests down to a mean chunk size of 1 iteration.",
    },
  };

  let currentBenchKey = "heterogeneous";
  const chartHost = document.getElementById("bench-chart-svg");
  const chartTitle = document.getElementById("bench-chart-title");
  const chartSub = document.getElementById("bench-chart-sub");
  const chartNote = document.getElementById("bench-chart-note");
  const chartTooltip = document.getElementById("bench-chart-tooltip");

  function renderChart(key) {
    currentBenchKey = key;
    const ds = BENCH_DATASETS[key];
    if (!ds || !chartHost) return;
    const isDark = document.documentElement.getAttribute("data-theme") === "dark";
    const gridCol = isDark ? "#263147" : "#e2dfd7";
    const axisCol = isDark ? "#9aa3b2" : "#5e6573";
    const textCol = isDark ? "#e6e8ec" : "#1f2430";
    const dotStroke = isDark ? "#0d121d" : "#f9f8f4";

    chartTitle.textContent = ds.title;
    chartSub.textContent = ds.subtitle;
    chartNote.textContent = ds.note;

    const W = 820;
    const H = 310;
    const padL = 70;
    const padR = 24;
    const padT = 22;
    const padB = 56;
    const pw = W - padL - padR;
    const ph = H - padT - padB;
    const n = ds.xLabels.length;

    const sx = (i) => padL + (i / (n - 1)) * pw;
    const sy = (v) => padT + ph - ((v - ds.yMin) / (ds.yMax - ds.yMin)) * ph;

    let svg = `<svg viewBox="0 0 ${W} ${H}" width="100%" height="auto" xmlns="http://www.w3.org/2000/svg" style="font-family: 'IBM Plex Mono', monospace;">`;

    for (let s = 0; s <= 5; s++) {
      const val = ds.yMin + ((ds.yMax - ds.yMin) * s) / 5;
      const y = sy(val);
      svg += `<line x1="${padL}" y1="${y.toFixed(1)}" x2="${W - padR}" y2="${y.toFixed(1)}" stroke="${gridCol}" stroke-width="1"/>`;
      svg += `<text x="${padL - 10}" y="${(y + 4).toFixed(1)}" text-anchor="end" font-size="11" fill="${axisCol}">${Math.round(val).toLocaleString()}</text>`;
    }

    ds.xLabels.forEach((lbl, i) => {
      const x = sx(i);
      svg += `<text x="${x.toFixed(1)}" y="${H - 28}" text-anchor="middle" font-size="11" fill="${textCol}">${lbl}</text>`;
    });

    ds.series.forEach((ser) => {
      const col = isDark ? ser.colorDark : ser.colorLight;
      const pts = ser.values.map((v, i) => `${sx(i).toFixed(1)},${sy(v).toFixed(1)}`).join(" ");
      svg += `<polyline fill="none" stroke="${col}" stroke-width="2.4" points="${pts}"/>`;
      ser.values.forEach((v, i) => {
        svg += `<circle cx="${sx(i).toFixed(1)}" cy="${sy(v).toFixed(1)}" r="4.6" fill="${col}" stroke="${dotStroke}" stroke-width="1.5" class="chart-dot" data-series="${ser.name}" data-x="${ds.xLabels[i]}" data-val="${v.toLocaleString()} ${ds.unit}"/>`;
      });
    });

    ds.series.forEach((ser, idx) => {
      const col = isDark ? ser.colorDark : ser.colorLight;
      const lx = padL + idx * 185;
      svg += `<rect x="${lx}" y="${H - 13}" width="12" height="4" rx="2" fill="${col}"/>`;
      svg += `<text x="${lx + 18}" y="${H - 8}" font-size="11" fill="${textCol}">${ser.name}</text>`;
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
      document.querySelectorAll("[data-bench-key]").forEach((b) => b.classList.toggle("active", b === btn));
      renderChart(btn.dataset.benchKey);
    });
  });

  // Init
  const initial = window.location.hash.replace("#", "");
  activateTab(TABS.includes(initial) ? initial : "overview", false);
})();
