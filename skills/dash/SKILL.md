---
name: dash
description: Use when the user types "dash" alone or as a command with optional context, or asks to speed up LLM inference, fit a model on limited hardware, or serve more users within latency and quality limits.
---

# Dash

`dash` is a complete request. Treat any following text as optional context, honoring explicit constraints. Infer the target from the current conversation, then the active project, configs and recent runs. Start with the best-supported target. Ask one focused question only if blocked.

**Separate what to run now from what to test next.** Switch only after repeated gains and all required checks, including task quality, pass. Missing evidence means keep the current setup. If none exists, say no setup is verified.

## Set the baseline

For chat, favor time to a correct answer. For serving, favor correct requests per second within deadlines. Respect hardware, budget and allowed changes. Never assume permission to spend. Without compute, use saved evidence and propose the cheapest decisive test.

Save the original recipe. Hold revisions, prompts, context, sampling, output limits, load and cache conditions fixed except for the variable under test. Verify device, precision, kernels and concurrency. Check memory for weights, runtime and cache together.

## Follow the evidence

- Locate the constraint. Separate queueing, prefill and decode. When unsure, pick a cheap probe that distinguishes competing explanations.
- Check prior trials and relevant implementations. Pick the reversible change with the highest likely benefit per minute. Predict which metric should move and why.
- Test one change against the current best. Log commands, results and failures. Update the diagnosis after each trial and repeat. Test interactions when evidence warrants it.
- Follow the bottleneck into scheduling, memory layout, kernels or model changes. Evaluate quantization and pruning separately against original quality. Verify the hardware accelerates the new format.

Use official benchmark CLIs such as `vllm bench`, `guidellm` or `llama-bench`. Never hand-time inference. In notebooks use `nohup ... &`, poll `/health` and stop only servers you started.

## Keep or revert

Interleave repeated runs to measure noise. Check actual completions for errors, truncation, loops and task correctness. Count correct, on-time requests only when scores and timings share request IDs.

Reserve time to recheck the finalist against the original on fresh cases. Stop at budget or when no promising test remains. Report the current recommendation first, then the next experiment. Include evidence, commands, trade-offs and rollback. Label predictions.
