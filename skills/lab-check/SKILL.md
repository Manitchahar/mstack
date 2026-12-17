---
name: lab-check
description: Inspect a downloaded Jupyter/Colab notebook (.ipynb) or LLM inference benchmark run, audit measurement validity, explain what changed vs previous labs visually, and drill interview takeaways. Use when checking a completed Colab/inference lab or vetting benchmark numbers.
---

# Lab Check

Audit an inference lab notebook or performance benchmark run so no fake numbers or shallow understanding slips through.

## Step 1: Parse the Real Artifact

- Locate and read the actual `.ipynb` file (code cells + saved cell outputs/errors) or benchmark logs.
- Check for silent failures: OOMs, CUDA fallbacks to CPU, truncated outputs, ignored flags, or dependency collisions (e.g., `torchaudio`/CUDA mismatches).

## Step 2: Benchmark Validity Audit

Before trusting or reporting **any** latency, throughput, TTFT, TPOT, or speedup number, verify all 6 checks:
1. **Native tooling:** Confirm official engine benchmarks (`vllm bench`, `guidellm`, `sglang.bench_serving`) were used — flag any custom Python `time.perf_counter()` timing loops as invalid for reporting.
2. **Real work happened:** Confirm outputs aren't empty, cached, early-EOS, or failing HTTP requests (check 200 OK completion counts).
3. **Warmup & repeatability:** Confirm warmup requests ran before measurement and variance/percentiles (`p50`/`p95`/`p99`) were captured, not just a single mean.
4. **Bottleneck identified:** Name what actually limited the number (compute-bound prefill, memory-bandwidth-bound decode, KV-cache capacity, host CPU, or concurrency cap).
5. **Hardware & flags honest:** Record exact GPU model and flags (e.g., `--enforce-eager` on T4, dtype/quantization, max-model-len).
6. **Apples-to-apples:** Confirm baseline and variant share identical prompts, output lengths, and concurrency.

## Step 3: Delta-First Visual Recap + Interview Drill

- **What changed vs. previous labs (Delta):** State in 2–3 plain-English sentences what new mechanism or tradeoff this lab proved compared to prior labs.
- **Visual summary:** Render a clean chart or Mermaid/HTML visual (using `html_preview` / `html_render` in T3 Code when comparing numbers/curves like throughput vs. p99 SLO knee) rather than dumping raw tables.
- **Interview drill:** End with **3 sharp inference-engineering interview questions** directly testing the concepts proven in this lab (wait for the user to answer if they want to practice, or offer concise answer keys on request).
