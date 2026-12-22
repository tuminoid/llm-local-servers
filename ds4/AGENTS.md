# ds4 runtime instructions

Root [AGENTS.md](../AGENTS.md) applies, with one declared exception: this
runtime is for interactive, large-model ("big brain") agentic use. The
fleet has no hardware large enough to run audit campaigns on DeepSeek and
GLM, so they are never tuned for, ranked by, or promoted on audit
throughput, and their AuditBench results are diagnostics. Capability Check
runs on every model and its failures are recorded.

Usage and knobs are in [README.md](README.md), measurements and verdicts
in [BENCHMARKS.md](BENCHMARKS.md).

## Invariants and retest conditions

- A version is a source commit with our patch; ds4 has no releases.
  `install.sh` applies `patches/<version>.patch` on top, and the launcher
  refuses a build tree at another commit or with any other change. A
  change to the patch for one profile is a new version of the same commit,
  `<commit>-2`: never edit a patch other profiles' results ran on. Delete
  a patch with its version.
  The patch types GLM tool arguments from the request's schema, else by
  whether the value parses as JSON, as ds4 already does on Qwen; upstream
  returns every GLM argument as a string. Drop that hunk when upstream
  types them. In Mistral 5's thinking-off mode, the patch ends the prompt
  with an empty thinking block so the model starts its final reply. It
  reproduces that block in prior off-mode turns to preserve the cached
  prefix. Retest plain replies, tool-result continuation and prefix reuse.
  The patch also keeps Mistral 5 stop tokens out of committed MTP drafts
  to avoid replaying the prompt at the end of generation.
  It evicts disk checkpoints least recently used first. Upstream ranks
  them by hits, so with clients interleaved on one slot, each client's
  newest snapshot (no hits yet) was evicted before its next turn, while
  restored snapshots the conversation had outgrown stayed, and that turn
  re-prefilled from token 0. The save of the outgoing session runs before
  the incoming request's lookup and may evict, so it keeps every entry
  that is a prefix of the incoming prompt; under recency a client back
  from a pause holds the oldest entries. Before recency, it evicts the
  snapshots the store extends: each turn stores a new file, and the
  restored predecessors, being recent, otherwise turned the whole budget
  over within minutes. It also marks each finished Mistral 5 prefill chunk
  as a valid checkpoint; upstream marks only the finished prompt, so every
  continued checkpoint during a cold prefill failed to stage. Upstream
  tracks the eviction defects in issues #1186 and #1266 and open PRs
  #1170, #986 and #1373; drop a hunk when its upstream equivalent merges.
  Retest with interleaved deep sessions: `kv cache evicted`,
  `kv cache skipped` and `ctx=0..` prefills in the log.
  It adds `--think-budget-tokens`, off by default: past the budget the
  server emits the model's own closing token, and the model answers. GLM
  5.3 Flash Q2 otherwise loops in its reasoning on some prompts until the
  output limit. Issue #898 requests it upstream; open PR #958 closes the
  reasoning relative to the request's output limit instead, and encodes
  `</think>` as plain text. Drop the hunk when upstream gains an absolute
  limit. Retest: `thinking closed at budget` in
  the log, followed by an answer that parses.
  ds4's own Makefile needs GNU Make's built-in rules, so `install.sh`
  clears the `MAKEFLAGS` this repository's Makefile exports.
- Model identity is the HF cache blob name, which is the LFS sha256 of the
  pinned revision's file. Never use `download_model.sh`: it follows `main`
  and relinks `ds4flash.gguf`. The launcher always passes `-m`.
- `/v1/models` lists compatibility aliases after the loaded model (V4
  Flash also answers as `deepseek-v4-pro`). The first card must equal
  `DS4_SERVED_NAME`; alias ids can switch thinking off, so clients name
  the first.
- Declare every sampling key, `min_p=0` included: ds4 applies its own
  `min_p` 0.05 when a request omits it. Tool-call syntax decodes greedily
  regardless; argument values keep the request temperature.
- Speculation runs only at `--mtp-exact-sampling`; ds4's default accepts
  greedy drafts at any temperature. Enable it per model on measurement:
  built-in MTP helped Qwen and hurt GLM. V4 Flash's DSpark drafter stalled
  inside tool calls and is not wired. Retest after an MTP or DSpark change
  in ds4.
- Disk KV checkpoints stay on by default. ds4 does not rewind its live
  state to a common prefix, and a resent history that drops reasoning
  diverges from it, so without checkpoints each agent step can re-prefill
  the whole conversation. GLM cannot rewind at all, and a growing
  conversation rarely lands on the checkpoint spacing, so its clients must
  resend `reasoning_content`. Retest: per-step `cached_tokens`, and
  `live kv cache miss` lines in the log.
- Checkpoints deliberately outlive a run, under the XDG cache rather than
  the run-scoped state directory: interactive sessions resume across
  restarts. Each model config gets its own directory and budget; the
  files hold prompt text. The server runs from the build tree, so the
  launcher rejects relative checkpoint and trace paths.
- A checkpoint records no RoPE scaling, and ds4 loads one saved at a
  smaller context (`ds4_kvstore.c` skips only larger ones). A change to a
  config's YaRN factor therefore needs its checkpoint directory cleared;
  the same text under different positions would load silently.
- The checkpoint budget is per config: ds4 saves one at a fixed token
  interval through a session, so the budget must hold a full-context
  chain of the model's checkpoint size, or deep checkpoints are evicted
  before their first hit.
- One slot by default. Concurrent sessions interleave prefill in 128-token
  chunks with decode and lost on every measured model.
- Metal kernels load relative to the build tree; `start.sh` changes into
  it before exec.
- ds4 has no `response_format`, so `json_schema` fails on every model; the
  check is advisory and never fails a model. Retest on a pin move.
- Validate with `make lint`, `make test` and the managed lifecycle for
  the changed config.
