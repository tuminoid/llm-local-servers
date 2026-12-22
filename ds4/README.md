# ds4 (DwarfStar)

[ds4](https://github.com/antirez/ds4) is a native C/Metal engine for a few
large MoE models. It serves only the GGUFs its project produces. Here it
runs them on Apple Silicon for interactive agentic use; where Splash serves
the same model, Splash takes the audits (see [AGENTS.md](AGENTS.md)).

Each config in `models/` names its model and artifact and says whether its
weights stay resident or stream from the SSD. Measured capabilities, speeds
and verdicts are in [BENCHMARKS.md](BENCHMARKS.md). No model enforces a
JSON schema: ds4 does not implement `response_format`.

## Use

```bash
make ds4-install                                  # clone and build the pinned commit
make ds4-pull MODEL=deepseek-v4.1-flash-1214-q2   # pinned GGUF into the HF cache
make ds4-start MODEL=deepseek-v4.1-flash-1214-q2  # loopback only
make ds4-status
make ds4-stop
```

`ds4-install` clones each pinned version (`DS4_VERSIONS` in the root
Makefile), or only the one a `MODEL` or an exported `DS4_VERSION` names, into
`~/.local/share/ds4/src/<version>`, applies its patch from `patches/` and
builds it with the Xcode command-line tools. To build one version in another
checkout of its commit, point `DS4_SRC` there; it must be clean or carry
only that patch.
`make ds4-capability` runs the Capability Check. `make ds4-bench` exists for
diagnosis only.

From opencode, use the `ds4` provider in
[opencode/ds4/opencode.json](../opencode/ds4/opencode.json); the model id
is the served name, for example `ds4/deepseek-v4.1-flash`.

## Knobs

Defaults are in `lib.sh` and the model configs.

| Variable | Effect |
| -- | -- |
| `DS4_SLOTS` | Resident sessions (`--batched-session`); each costs its full-context KV |
| `DS4_KV_DISK` | Disk KV checkpoints; 0 turns them off |
| `DS4_KV_DISK_DIR` | Checkpoint root, one subdirectory per model config |
| `DS4_KV_DISK_MB` | Checkpoint budget per model config |
| `DS4_KV_CONTINUED_INTERVAL_TOKENS` | Spacing between disk checkpoints during a session |
| `DS4_THINK_BUDGET_TOKENS` | Generated tokens after which ds4 closes the reasoning; unset is no limit |
| `DS4_MTP` | Built-in MTP speculative decoding at exact sampling, where supported |
| `DS4_TRACE` | Trace file for prompt rendering, cache decisions and tool parsing |
| `DS4_PORT` | Loopback port |

Disk checkpoints persist across restarts and contain prompt text; clear
`DS4_KV_DISK_DIR` only with the server stopped. Traces also contain
prompts.
