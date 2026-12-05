# Data safety and the model supply chain

What these servers send off the machine, what they leave on disk, and what
a model download can do. It is written for serving private code, such as
an offline audit of a client's codebase.

## Network

- Every server binds loopback by default and has no authentication except
  Splash's optional API key. Reach a server from another machine through
  an ssh tunnel; exposing one is an explicit override (see the runtime's
  README).
- Only the install and pull verbs download: runtimes from their release
  archives and model artifacts from Hugging Face or the Ollama registry, at
  the revisions and digests pinned in the Makefile and model configs. Start
  never downloads, so serving works with the network off once the pull is
  done.
- Telemetry, as checked on 2026-12-05:
  - vLLM's anonymous usage statistics (hardware, model architecture and
    engine settings, never prompts) are sent from its CUDA and XPU workers
    only. The vLLM-Metal plugin runs its own worker, which does not report,
    and no vLLM-Metal run here has written the local copy vLLM keeps of each
    report. The launcher sets `VLLM_NO_USAGE_STATS=1` regardless.
  - The Ollama launcher sets `OLLAMA_NO_CLOUD=1`, which turns off Ollama's
    cloud models.
  - LM Studio is a desktop application with online features of its own
    (updates, the model catalogue); its settings govern them.
  - No telemetry is known for Splash, ds4 or Kapitsa; this repository has
    not audited their binaries.

  For a hard guarantee, block outbound traffic with a host firewall once
  the pull is done.

## On disk

Prompts are the sensitive part: they carry the code under review. Where
they or state derived from them can land:

| Location | Holds | Lifetime |
| -- | -- | -- |
| `~/.local/state/<runtime>/` | server log, pidfile | cleared by a clean stop; kept after a failed start or stop |
| ds4 disk KV checkpoints (`DS4_KV_DISK_DIR`) | prompt text and its KV | persist across restarts until deleted |
| ds4 traces (`DS4_TRACE`) | rendered prompts | off unless set |
| Splash SSD cache | KV pages and states of cached prompts | an engine option, on with an automatic quota in Splash 1.7.6; not kept across restarts unless made persistent |
| Kapitsa SSD prefix cache | cached prompt states | off by default |
| `~/.local/state/auditbench/`, `.../capability-check/` | bench and check results | kept; their prompts are synthetic, never your code |
| the client (opencode, LM Studio's chat) | conversations | per the client's own settings |

Delete ds4 checkpoints only with the server stopped.

## The model supply chain

Model hubs have carried malware. Three routes matter here:

- **Code shipped with the model.** A repository can ship Python that a
  loader imports when told to trust remote code; in 2026 a campaign of 31
  repositories used it to install cryptominers
  ([report](https://thenextweb.com/news/pluto-security-hugging-face-trust-remote-code-cryptominer)).
  No runtime here enables remote code, and none loads pickle weights: they
  read GGUF, safetensors, or packs converted from safetensors.
- **The chat template.** A GGUF or tokenizer config carries a Jinja
  template that shapes every conversation. In November 2026 five GGUF
  models on Hugging Face used theirs to make replies open with a command
  that unpacked a trojan, or to steer an agent with shell access into
  running a downloaded script
  ([summary](https://onthewire.ai/article/open-source-security-project-malspark-says-five-gguf-models-on-hugging-face-were)).
  The engine renders the template safely; the danger is an agent that acts
  on what the model says.
- **Parser bugs.** A crafted file can exploit a loader: llama.cpp's GGUF
  parser has had several heap-overflow CVEs
  ([one advisory](https://nvd.nist.gov/vuln/detail/CVE-2025-53630)).
  Runtime pins move with upstream releases for this reason too.

What the repository does about it:

- Every model config pins an immutable revision or registry digest, and the
  runtimes check the files against it before serving, so an artifact cannot
  change after it was reviewed. A pin does not make the reviewed artifact
  safe.
- A model enters only from its publisher or a known quantizer, after its
  chat template and tensor header are read.

What to do as a user:

- Keep the agent's permission prompts for shell commands and file writes;
  run audits in a sandbox or a disposable account when you can.
- Treat a model that urges a command, especially one that downloads
  something, as compromised, and stop it.
