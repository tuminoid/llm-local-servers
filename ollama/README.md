# Ollama server

Script-managed Ollama server for local models. It does not manage a systemd
service.

Serving benchmarks follow
[AuditBench v3](https://github.com/tuminoid/llm-audit-bench).
Ollama operating points still require
`OLLAMA_BENCH_JOBS` to match the effective runner slot count.

## macOS MLX baseline

The same scripts run the local Apple Silicon baseline (M5 Max, 128 GB
unified memory, macOS 26). `make ollama-install` selects the official
universal `ollama-darwin.tgz` for the pinned version, verifies its own
reviewed digest (`OLLAMA_ARCHIVE_SHA256_DARWIN`), and recreates the Linux
`bin/` plus `lib/ollama/` layout under the managed runtime root -- the binary
searches `<exe dir>/../lib/ollama` for its bundled MLX and llama.cpp
runtimes, so a bare binary would silently lose them. Do not substitute a
Homebrew build: an M5 report showed the Homebrew-linked MLX build missing
NAX kernels that the official archive uses.

Runner selection is an artifact fact, not a host or env setting: a registry
tag whose manifest is `model_format: safetensors` (for example
`nemotron-3.5-lightning:30b-a3b-mlx`) is dispatched to the MLX runner, while
GGUF tags keep using llama.cpp. The MLX profiles are named for the artifact
with an `-mlx` suffix. On the M5, Qwen3.6 and Qwen3.8 are served by Splash,
not Ollama.

The fleet default runtime is the root Makefile's `OLLAMA_VERSION`, for
every profile. A profile that needs another release declares it with
`OLLAMA_RUNTIME_VERSION`. None does now: the M5's MLX profiles
left their older release once the MLX memory runaway retest passed on
0.40.6 ([BENCHMARKS.md](BENCHMARKS.md)).

Install a per-profile runtime with the reviewed digests recorded beside it in
the root Makefile.

The MLX runner serializes requests through a single slot and keeps
its KV cache at model precision. `OLLAMA_NUM_PARALLEL`,
`OLLAMA_KV_CACHE_TYPE`, and `OLLAMA_FLASH_ATTENTION` are ignored on that
path, which is why the MLX profiles carry `OLLAMA_KV_CACHE_TYPE=mlx-native`:
the launcher accepts it as documentation and forwards no cache-type
environment. Concurrent requests queue; they must not be reported as
parallel execution, and the benchmark's effective-runner check enforces one
job.

Status on this host reports the runner (`mlx` with engine version and
device, or `llama.cpp` with slots), the `/api/ps` allocation and context,
process RSS, and each group member's `footprint` phys footprint, which is
the process-owned unified-memory total including Metal allocations. With
`OLLAMA_DEBUG=1` the loaded `mlx_metal_v4` variant line is the Metal 4
evidence on M5. Teardown proof on unified memory is the verified-empty
process group; there is no separate VRAM counter to poll, so `stop.sh`
reports the group release instead of a GPU baseline.

macOS ships no `setsid`; the detached launcher falls back to bash job
control, which gives the server its own process group -- the same handle the
pidfile teardown signals.

## Artifact identity

Every model config pins a reviewed Ollama registry manifest digest and its
expected format and native context. Before AuditBench starts, the adapter
checks `/api/tags` and `/api/show`, then confirms `/api/ps` loaded that same
digest. A moved alias, changed quantization, unexpected architecture, or stale
local pull fails explicitly instead of producing a result under the old model
name. Review and update the config expectation, then pull and rerun when an
artifact change is intentional.

## Install and launcher

`make ollama-install` verifies the official release checksum and extracts it
under `${XDG_DATA_HOME:-~/.local/share}/ollama/runtime/`; it does not need
root. Model blobs stay in Ollama's normal per-user model store.

The launcher binds `127.0.0.1:11434`, enables Flash Attention, uses the
profile's KV type, keeps one model loaded, and gives llama.cpp a 1024 MiB
GPU-fit margin. For a quick
allocation check without the throughput workloads:

```bash
make ollama-bench MODEL=nanbeige4.3-33b-q4km OLLAMA_BENCH_LOAD_ONLY=1
```

### Parallelism limitation

Qwen3.8 (Saluki) declares the internal `qwen35` architecture, and Qwen3.6
and Ornith `qwen35moe`. Ollama's scheduler blocklists both families
from parallel requests and forces `-np 1` even when `OLLAMA_NUM_PARALLEL=2`:

```text
model architecture does not currently support parallel requests
architecture=qwen35
```

Upstream issue `ollama/ollama#4165` tracks the limitation. Unmerged PR
`ollama/ollama#17144` removes the guard after the original llama.cpp recurrent
state crash was fixed, but this server stays on an official binary for now.
These profiles and all their recorded benchmarks therefore use one slot.

## Using it from opencode

The generated providers `ollama` and `ollama-mlx` (`127.0.0.1:11434`) list every
config here, keyed by the `OLLAMA_MODEL` tag. The entries declare no reasoning,
because the capability check verifies Ollama reasoning only on its native API,
not on `/v1`. See [opencode/README.md](../opencode/README.md).

```bash
OPENCODE_CONFIG=/path/to/llm-local-servers/opencode/ollama/opencode.json opencode
```

## Runtime state

Pidfile, log, and the pre-start GPU baseline live under
`${XDG_STATE_HOME:-~/.local/state}/ollama/`. The detached launcher uses a new
process group. Stop signals only that recorded group, then verifies that GPU
memory returned to within 512 MiB of the baseline.
