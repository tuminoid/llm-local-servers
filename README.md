# llm-local-servers

Measured, Makefile-driven local LLM serving on Apple Silicon Macs. The
managed runtimes are those with a directory here, each with one portable
config per model, host-adaptive launchers, and benchmark and
capability results per Mac ([Results by hardware](#results-by-hardware)).
The workload everything is tuned for is deep-context security-audit calls;
[AGENTS.md](AGENTS.md) states the mission and the invariants.

Each hardware keeps the best provider per model: one runtime, chosen by
Capability Check v4 and then the AuditBench session rate.

Serving performance is measured with AuditBench v4, and engine and model
compatibility (API semantics and clean audit-shaped work) is gated with
Capability Check v4. Both live in the sibling [llm-audit-bench](https://github.com/tuminoid/llm-audit-bench)
repository (`docs/PROTOCOL.md` and `docs/CAPABILITY.md` are the
canonical protocol documents); this repository holds the runtime
adapters, model configs, and results.

New to local serving? [docs/INTRODUCTION.md](docs/INTRODUCTION.md) explains
the concepts these documents assume. Before serving private code, read
[docs/SAFETY.md](docs/SAFETY.md): what leaves the machine, what stays on
disk, and the model supply chain.

## Quickstart

On an Apple Silicon Mac (M3 or newer, macOS 26.4 or newer, 36 GB or more
of unified memory) with `uv` installed, this serves one model with Splash
and points opencode at it. The model is an example; the measured choices
are under [Results by hardware](#results-by-hardware).

```bash
git clone https://github.com/tuminoid/llm-local-servers
cd llm-local-servers
make splash-install                          # pinned runtime, digest verified
make splash-pull MODEL=swift-qwen4-35b-a3b   # pinned weights; a large download
make splash-start MODEL=swift-qwen4-35b-a3b
make splash-status                           # running, with which model

export OPENCODE_CONFIG="$PWD/opencode/splash/opencode.json"
opencode models splash                       # the model id to pick
# now run opencode in your own project; when done, back in this directory:
make splash-stop
```

When something goes wrong:

- Every target checks the host tools it uses and names any missing one.
- `make status` shows which runtimes run and with which model;
  `make splash-logs` follows the server log. A failed start or stop keeps
  its log under `~/.local/state/<runtime>/` as evidence.
- Splash refuses a start whose memory plan does not fit the Mac instead of
  loading; quit memory-heavy apps or serve a smaller model.
- Only the model the server was started with answers; take its id from
  `opencode models <provider>`.
- Stop one server before starting another on the same runtime.

## Setup

1. Optional, only for bench, capability and development targets: clone
   [llm-audit-bench](https://github.com/tuminoid/llm-audit-bench) beside
   this repository, or point `AUDIT_BENCH_DIR` at an existing checkout.
   The harness is standard-library Python; there is nothing to install.
   Serving does not need it.
2. Install the runtime you intend to serve with. Host tools are yours
   to provide: `uv`, `python3`, `curl` and `tar` everywhere, plus what a
   runtime names; every target checks the tools it uses and names any
   missing. Prerequisites and host-tuning rationale are in each runtime
   directory's `README.md`.

Development needs `shellcheck`, `markdownlint-cli2`, and Python 3.10 or
newer for `make lint` and `make test`. CI installs the linters at the
versions pinned in `uv.lock` and `package-lock.json`.

## Running

Everything runs from the repository root through make; `make help`
prints the full list. The lifecycle verbs are uniform across runtimes:

| Verb | Does |
| -- | -- |
| `make <runtime>-start MODEL=<name>` | Start detached, wait until serving |
| `make <runtime>-stop` | Stop by pidfile, verify the GPU or process group was released |
| `make <runtime>-status` | Process, memory split, context allocation, KV sizing |
| `make <runtime>-logs` | Follow the server log |
| `make <runtime>-bench MODEL=<name>` | Run AuditBench v4 |
| `make <runtime>-capability MODEL=<name>` | Run Capability Check v4 |

where `<runtime>` is a runtime directory's name, plus its `install` and
`pull` verbs for runtime and model installation.
`MODEL` names a config file in that runtime's `models/` directory, never a
served model ID or registry tag; there is deliberately no default model.
`make status` shows whether each local runtime is running, and with which model.

Every bench and capability run retains its JSON under
`~/.local/state/auditbench/` or `~/.local/state/capability-check/` on the
host that ran it. In the llm-audit-bench checkout, `uv run audit-bench
--list` and `uv run capability-check --list` index them, and `--show FILE`
re-prints one.

Servers bind loopback by default; reach one from another machine through
an ssh tunnel. Exposing one is a deliberate override that needs
authentication (see the runtime's README).

## Using the servers from opencode

Each provider has a generated opencode config; usage, the provider
table and how the files are generated are in
[opencode/README.md](opencode/README.md).

## Contributing

Issues, not pull requests: see [CONTRIBUTING.md](CONTRIBUTING.md).

## Results by hardware

Each page ranks the measured profiles by `score^2*s/h`: completed audit
sessions per hour (AuditBench v4, at the optimal stream count) times the
square of the vulnerability score (Capability Check v4, which a profile must
pass to rank). It also lists the interactive profiles and gives every
profile's capability verdict. Each Mac has one page under
[docs/hardware/](docs/hardware/), such as [Apple M5 Max, 128
GB](docs/hardware/apple-m5-max-128gb.md).
`make models` prints the picks, ranking and interactive profiles of the
page for the Mac it runs on, or of `HARDWARE=<slug>`.

With less memory than the page's hardware, a profile whose weights and KV
cache do not fit runs slower or not at all; with more, the ranking still
holds and longer contexts may fit. Rates compare only within one page, and a
MoE or hybrid row is not comparable with a dense one.
