# ollama/

Script-managed Ollama server. User-facing operation and memory rationale live
in [README.md](README.md); shared server conventions live in
[../AGENTS.md](../AGENTS.md).

## File inventory

| File | Role |
| -- | -- |
| `install.sh` | Verified user-local Ollama runtime install |
| `lib.sh` | Runtime paths, binary resolution, pid, API, and GPU helpers |
| `start.sh` | Foreground launcher and environment policy |
| `run.sh` | Detached launcher and API readiness wait |
| `pull.sh` | Model pull through the running server |
| `status.sh` | API allocation, CPU/GPU split, RAM, and per-process footprint report |
| `bench.py` | Ollama adapter, live artifact identity and effective-slot guards for shared AuditBench v3 |
| `capability.py` | Native Ollama adapter for the shared Capability Check |
| `stop.sh` | Recorded-process-group teardown and release check |
| `models/*.conf` | Portable model facts |
| `Makefile` | Guard with no runnable targets |

## Invariants

- Never add systemd operations. The launcher owns one detached process group
  and one pidfile, and refuses to compete with an active Ollama service.
- Run every operation through a root Makefile target.
- Keep runtime binaries, models, pidfiles, logs, and benchmark output outside
  the repository.
- Keep the server on loopback. Ollama has no authentication on this endpoint.
- Never assign `HOME` or an XDG variable to relocate Ollama. Upstream hardcodes
  `~/.ollama/id_ed25519`.
- `pull.sh` must require the pidfile-owned server before contacting the API;
  an unmanaged process must never receive a model pull.
- On Apple Silicon a GGUF profile carries only tensor types the vendored
  llama.cpp's Metal backend computes: one it refuses (NVFP4 matmul before
  Ollama 0.40.19, as in NVIDIA's Bolt GGUF) stays on the CPU and the GPU
  waits on it every layer. Check the header's tensor types before adding a
  profile, and the load log's weight buffers (only the token embeddings
  CPU-mapped) on first start.
- A Qwen3.5-family profile (`qwen35`, `qwen35moe`) stays at
  `OLLAMA_NUM_PARALLEL=1`. Ollama 0.32.14 forced both architectures to one
  request slot, and the benchmark's effective-runner check rejected
  requested 2x and 4x profiles; no later release has been tested for more.
  Do not claim multi-slot support without repeating full-context
  correctness tests.
- Ollama 0.40.7 runs the `nemotron_h_moe` runner (Nemotron 3.5 Bolt) on
  one slot: a start with `OLLAMA_NUM_PARALLEL=4` served one, and the
  effective-runner check refused the 4x bench.
- Keep the benchmark job count equal to `OLLAMA_NUM_PARALLEL`.
- A model card that requires its returned reasoning in the history declares
  `OLLAMA_PRESERVE_REASONING=1`. `bench.py` and `capability.py` both forward
  it; the capability adapter builds its own `CapabilityConfig`, so the
  harness's `CAPABILITY_PRESERVE_REASONING` alone never reaches it. On the
  llama-server (GGUF) path Ollama drops that field before the template sees
  it; a conf whose template splits `</think>` out of content also declares
  `OLLAMA_REASONING_INLINE=1`, and both adapters then resend the reasoning
  inside content. Inline does nothing without preserve.
- Keep Flash Attention enabled when using quantized KV. q8 is the quality-safe
  default; q4 is an explicit experiment.
- Each conf declares its model's minimum Ollama release as
  `OLLAMA_MIN_VERSION`. Profiles run on the root Makefile's default unless
  their conf declares `OLLAMA_RUNTIME_VERSION`. Update a runtime's version
  and all reviewed per-platform GitHub asset digests
  (`OLLAMA_ARCHIVE_SHA256_DARWIN`, from the release's
  `sha256sum.txt`) together.
- 0.40.x keeps a second model index, `manifests-v2/` (one symlink per tag
  to its manifest, stored as a blob), beside `manifests/`, and prefers it.
  0.40.1 rewrote older GGUF tags on first load (a `llamacpp/` runner
  manifest plus new config and params), breaking digest pins in a shared
  store; 0.40.3 kept every pin across its loads. A store 0.40.1 touched can
  hold v2 links to blobs since removed: 0.40.3 then logs "bad manifest" and
  drops the tag from `/api/tags`, so the adapter finds no entry. Move such a
  dangling link aside (it is evidence, not data) and the tag lists again at
  its legacy manifest. Back up `manifests/` and `manifests-v2/` before a new
  0.40.x release touches a store. 0.40 also refuses a relative
  `OLLAMA_MODELS`; start.sh makes it absolute.
- The macOS install extracts the flat universal `ollama-darwin.tgz` into
  `lib/ollama/` and moves the CLI to `bin/ollama`, recreating the Linux
  layout. The binary resolves its bundled MLX and llama.cpp runtimes from
  `<exe dir>/../lib/ollama` (upstream `ml/path.go`); installing the bare
  binary silently loses the MLX runtime. Never use a Homebrew build for the
  measured baseline: an M5 report showed it missing NAX kernels.
- Runner dispatch is decided by the artifact: a `model_format: safetensors`
  manifest takes the MLX runner, GGUF takes llama.cpp. There is no env
  switch. MLX profiles are named for the artifact (`-mlx` suffix) and never
  replace the GGUF profiles.
- The MLX runner serializes requests through one slot and ignores
  `OLLAMA_NUM_PARALLEL`, `OLLAMA_KV_CACHE_TYPE`, and
  `OLLAMA_FLASH_ATTENTION`. MLX profiles set
  `OLLAMA_KV_CACHE_TYPE=mlx-native`, which start.sh accepts as documentation
  and does not export. Do not report queued MLX requests as concurrency; the
  benchmark's effective-runner check treats MLX as one slot.
- Ollama starts llama-server with its host-RAM prompt cache at the
  llama.cpp default (8 GiB) and no flag to change it. On unified memory a
  saved prompt's state comes out of the model's own headroom, so a conf
  whose weights leave no room for it sets `OLLAMA_CACHE_RAM` (MiB, exported
  as `LLAMA_ARG_CACHE_RAM`); every other profile keeps the default, which
  spares a full prefill when conversations take turns on one slot.
- MLX context maxima are measured per model and digest and never copied
  between models. A Qwen3.8 NVFP4 profile (since dropped) at native 262,144
  exhausted the M5 Max's 128 GB unified memory ~192k tokens into a 246k
  prefill and hard-reset the machine: the MLX runner wires only the model
  and nothing bounds KV growth before the OS dies. Raising any MLX context
  is a supervised experiment with a memory watchdog, never a config
  default.
- Teardown proof is the verified-empty process group: unified memory is owned by
  the group, and there is no separate VRAM counter. status.sh reports
  `footprint` phys footprints per group member. macOS has no `setsid`; run.sh
  falls back to bash job control for the detached process group.
- New and replacement measurements follow [AuditBench
  v3](https://github.com/tuminoid/llm-audit-bench). Publish only canonical
  results, imported into the hardware record (`make results-import`) in the same
  change. Never combine a retired-harness rate with AuditBench or project
  results between hosts.
- Ollama does not expose the fungible pool size used by vLLM: the hardware
  pages label its KV figure `allocated` (configured context times slots).
  Never turn context length into a claimed pool size.
- Keep effective runner slots, measured streams, and residency explicit.
  AuditBench caps every phase at the effective slots and allocated context.
- Every model config pins the reviewed registry manifest digest plus expected
  format and native context. `bench.py` resolves `/api/tags` and `/api/show`,
  validates those facts, then confirms `/api/ps` loaded the same digest before
  AuditBench starts. A tag update is an artifact update: review the new
  metadata, change the expectation, and rerun rather than silently accepting
  the alias movement. Architecture and quantization expectations are required
  where the runtime exposes stable values; sparse MLX metadata may omit one.
- AuditBench also retains hashes of the exact harness, adapter, and model
  config plus the current launcher `config:` lines, effective runner, slot
  count, KV policy, allocation, and loaded digest. Keep those fields tied to
  the live managed process rather than reconstructing them from documentation.
- llama.cpp can print raw tokenizer bytes that are not valid UTF-8. Python
  consumers of the managed server log must decode with replacement so identity
  and runner checks do not fail before inference.
- Stop by the recorded process group, never by a command-line pattern.
- `start.sh` refuses a binary whose version differs from the effective
  `OLLAMA_VERSION` (the fleet default or the conf's `OLLAMA_RUNTIME_VERSION`),
  on top of the per-model minimum. The managed path encodes the version; the
  guard exists for an explicit `OLLAMA_BIN` naming another runtime.

## Verification

Run the complete lifecycle:

```bash
make lint
make ollama-install
make ollama-start MODEL=nemotron-3.5-lightning-30b-mlx
make ollama-status
make ollama-capability MODEL=nemotron-3.5-lightning-30b-mlx
make ollama-bench MODEL=nemotron-3.5-lightning-30b-mlx
make ollama-stop
```

`OLLAMA_BENCH_JOBS` must match the effective `OLLAMA_NUM_PARALLEL`; the adapter
rejects a mislabeled operating point before AuditBench starts. Canonical
near-context capacity submits canonical stream counts up to that effective
limit at 15/16 of configured context. A multi-slot claim requires those
requests to complete in every active slot, not only a successful load-only
probe. MLX profiles are one-slot results.
