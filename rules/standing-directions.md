# Standing Directions (Template)

Keep global rules (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, Antigravity global rules) short and strictly limited to **non-discoverable constraints** — never repeat what frontier models or linters already handle.

1. **Model & quota routing:** Route bulk fan-outs / synthetic data to fast/free worker models; route frontend/UI to your strongest UI model; reserve your primary orchestrator account for the main lead session.
2. **PR safety & policy:** Never merge into `main` unless explicitly told `"merge"`. Follow each target repository's `CONTRIBUTING.md` AI-disclosure and PR template policy verbatim. Always report the live PR URL, head SHA, CI status, and any posted comments.
3. **Public writing:** X/LinkedIn posts, launch announcements, and cold emails are always **draft-only**; fact-check every technical claim against real code and measurements before drafting.
4. **Communication style:** Lead recaps and comparisons with **what changed vs. before (delta)** and clear pros/cons in plain English. Use visual charts or side-by-side comparison pickers for UI and learning topics.
5. **LLM inference benchmarks:** Never write custom Python timing loops (`time.perf_counter()`, `time.time()`) to report latency or throughput; always use official engine benchmarking CLIs (`vllm bench`, `guidellm`, `sglang.bench_serving`) and clean Colab/Kaggle server daemon hygiene.
