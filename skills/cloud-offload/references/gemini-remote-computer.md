# Gemini Remote Computer Reference

Gemini Task mode gives the model its own small Linux VM. This skill has no direct CLI route to it: the Gemini agent runs the commands. To use it, delegate a job to a Gemini web agent (for example an AGY-Gemini ACP provider in T3 Code) and tell it which computer to use.

## Two computers, easy to mix up

| Tool the Gemini agent calls | Where it runs |
|---|---|
| `execute_bash` (built in) | Google's remote VM. Uses no local RAM or CPU. |
| `run_command` (AGY-Gemini connector) | **The user's PC.** Not an offload. |

An agent told only to "run this" may pick either one. Always name the tool.

## What a probe found (2026-12-26)

- Debian 12 x86_64, 2 vCPUs, ~8 GB RAM, 20 GB disk at `/home/spark`, no GPU, non-root user.
- Present: Python 3.11, pip, Node 18, npm, git, gcc, make, Java 17, numpy, pandas.
- Missing: uv, pytest, torch, cmake, Go, Rust, Docker.
- **No internet by default:** DNS fails, so `pip install`, `npm install` and `git clone` all fail. `request_internet_access` changes a user setting. Never call it unless the user asked.
- A command that runs longer than 10 seconds moves to the background. The agent checks it with `manage_task`.
- **One VM per account, shared by its tasks.** Folders from earlier tasks stay in `/working_dir`. Never leave private data there, and do not assume a clean machine.
- No direct file transfer. Files move only as text through the model's context. One 27 KB file arrived with a matching SHA-256, but large or binary files are not practical.

## Good and bad fits

- **Good:** self-contained calculations, standard-library or numpy/pandas scripts, small C or Java programs, checking one pasted file.
- **Bad:** repo test suites, anything that installs packages, large inputs or outputs, GPU work, secrets. Use Kaggle or Cloud Shell. Pasted content goes to Google.

## Delegation prompt

Fill in the script and send this as the whole task:

```text
Run this ONLY on your built-in remote Linux computer (execute_bash).
Do NOT use the connector's run_command: that runs on the user's PC.
Do not enable internet access or change any setting.
If you have no built-in remote computer, reply exactly NO REMOTE COMPUTER and stop.
First run: uname -s; nproc; hostname
Then save and run this script, and wait for it to finish:
<script>
Reply with the raw output and exit code. Never estimate or invent output.
```

## Check the result

The report is model text, so prove that the work ran:

1. `uname -s` must say `Linux`. On a Windows PC, anything else means it ran locally.
2. Have the script print a value the agent cannot guess, such as a SHA-256 of its output, and recompute it locally when that is cheap.
3. For text files copied in or out, compare SHA-256 on both sides.
