# Google Cloud Shell Reference (Temp SSH Flow)

Verified procedure for running one-off Linux x86_64 commands on a signed-in Google Cloud Shell without leaving persistent SSH access behind.

## Verified Environment Facts
- OS: Linux x86_64 (`4` logical CPUs, `15994 MiB` RAM, cgroup v2)
- Persistent `$HOME`: `4901 MiB` total (`~4628 MiB` free when last checked). Everything outside `$HOME` resets when the VM stops.
- Pre-installed tools seen: Python `3.12.3`, Node `v26.15.0` (may need nvm/devshell PATH lookup), `git 2.43.0`, `gcc`, `docker`, `java`, `rustc`.
- Limits: `50h/week` default quota, `40 min` idle timeout (non-interactive), `12 hr` max session.

## Exact API + SSH Rules
1. Fetch bearer token via `gcloud.cmd auth print-access-token --quiet` (with `CLOUDSDK_CORE_DISABLE_PROMPTS=1`). Never print the token.
2. REST base: `https://cloudshell.googleapis.com/v1/`, environment: `users/me/environments/default`.
3. Poll long-running operations until `op["done"]` is true; abort if `"error" in op`.
4. **Key format gotcha (avoids HTTP 500 `INTERNAL`):**
   - Generate a temporary **RSA-3072** key (`ssh-keygen.exe -q -t rsa -b 3072 -C cloudshell -N "" -f <key>`).
   - Register **only `TYPE DATA` without the comment**:
     ```python
     pub = " ".join(key.with_suffix(".pub").read_text().split()[:2])
     ```
   - `ed25519` and keys submitted with a trailing comment previously triggered `500 Internal error encountered.` on `:addPublicKey`.
5. If `state == "SUSPENDED"`, call `:start` first, wait until `state == "RUNNING"`, then call `:addPublicKey` with `{"key": pub}`.
6. Connect with `ssh.exe`:
   - `-T -F NUL -o BatchMode=yes -o IdentitiesOnly=yes -o ForwardAgent=no -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=<temp_hosts> -o ConnectTimeout=12 -o LogLevel=ERROR -i <key> -p <sshPort> -l <sshUsername> <sshHost> bash -s`
   - Do not print raw `sshHost` or `sshUsername` in logs if avoidable.
   - Retry transient exit code `255` a couple of times after `2s` sleep (SSH propagation delay after `:addPublicKey`).
7. **Mandatory cleanup (`finally` block):**
   - Re-read `users/me/environments/default`.
   - If the matching key (`s.split()[:2] == pub.split()[:2]`) is still present, call `:removePublicKey` with `{"key": matching_entry}` and wait for completion.
   - Re-read again to verify the key is absent.
   - Delete the temporary local directory holding the private/public key and `known_hosts`.
8. Clean up large build outputs/caches in `$HOME` before finishing so the 5 GB limit stays healthy.
