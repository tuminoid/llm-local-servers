# ds4 measurements

ds4 serves models too large for any fleet host to run audit campaigns on,
so most of these are interactive-use measurements, not audit-throughput
rankings. `qwen3.8-flash-next-q4`'s canonical session is on the
[Apple M5 Max](../docs/hardware/apple-m5-max-128gb.md) page; Splash serves the
same model for audits faster.

## Apple M5 Max

Results on this hardware are on its page,
[Apple M5 Max, 128 GB](../docs/hardware/apple-m5-max-128gb.md).

## Interactive measurements

The rows below: Apple M5 Max (128 GB,
macOS 27.0), ds4 `0aaea5a`, the pinned
GGUFs in `models/`, 262,144 configured context, one slot and one stream,
each config's declared sampling. Measured 2026-09-30 to 2026-10-02 with the
pre-commit form of this directory (dirty tree), so every JSON is
`publishable: false`; most rows are one sample. The
`deepseek-v4.1-flash-q2` column is the 1017 checkpoint, measured
2026-10-19 at the 1017 card sampling.

### Mistral 5 Nano MXFP4 interactive trial (2026-12-19)

On the 128 GB M5 Max with ds4 `3ac9b79`, one Metal stream at 131,072
configured tokens.
Three runs per setting at the model config's sampling, 512 output tokens
each. At 957 prompt tokens, exact-sampling MTP reduced median request
latency from 8.98 s to 8.14 s. At 13,057 prompt tokens the medians were
20.45 s and 20.24 s.

Before the stop-token fix, accepting an MTP stop token triggered a second
prefill and the 180 s client timeout expired. With the fix, a cold
120,841-token lookup completed in 124.56 s. Another lookup at the same
depth completed in 9.62 s after restoring 112,640 tokens from disk.
Both follow-ups reused 120,887 live tokens and completed in 0.36 s.

The server rendered all three documented thinking levels distinctly.
Closing the thinking block in the prompt kept reasoning out of the
thinking-off replies, including a tool-result turn and three sampled
streaming repetitions.

### Mistral 5 Nano MXFP4 full-context trial (2026-12-19)

On the same hardware and runtime, ds4 planned 74.76 GiB for one resident
session at the model's full 1,048,576-token window. A cold
1,026,313-token lookup completed in 1,947.58 s. Thinking-off follow-ups
initially missed the cached prefix because the renderer omitted the
empty thinking block from past replies.

After preserving the block, a normal chat history reused 276,007 tokens
from disk and 276,027 on a live follow-up. Replaying the serialized
near-limit transcript restored 1,026,315 tokens in a 4.41 s request and
reused 1,026,333 on a 0.31 s live follow-up.

## Capability Check v3

The ds4 capability rows are on the
[Apple M5 Max](../docs/hardware/apple-m5-max-128gb.md#capability-check) page.

- Schema enforcement is broken on every model because ds4 has no
  structured output: `ds4_server.c` never parses `response_format`. It
  never gates. Each model writes a valid document when the schema is
  stated in words.
- Qwen3.8-Flash-Next scores +0.86, the highest on the M5. V4 Flash passes
  with three format failures (33 of 36 clean) and V4.1 Flash with two (34
  of 36, the same +0.71), in 10.9 hours from SSD. GLM failed on its tool
  calls until patched.
- GLM's tool parser emits every argument as a JSON string
  (`tool_call_json_args_add(..., "true")` in its `<arg_value>` parser), so
  `{"issue_number": 42}` arrives as `"42"`. GLM's tool format carries no
  types and ds4 does not consult the request's schema; DeepSeek's DSML has
  a per-parameter `string=` attribute and is unaffected. Upstream still
  does this at `b3f5018` (2026-11-03). `glm-tool-args.patch` types each
  value from the request's schema, else by whether it parses as JSON, as
  ds4's Qwen parser does; patched, GLM passes (2026-11-26, 33 of 36 clean,
  fitness 7 of 8: one format, one instruction and one runaway failure) and
  runs 4.86 sessions/h at one stream.

## Speed

The launcher defaults: disk KV checkpoints on, MTP at exact sampling on
Qwen only.

| | `qwen3.8-flash-next-q4` | `deepseek-v4-flash-q2` | `glm5.3-flash-q2` | `deepseek-v4.1-flash-q2` |
| -- | --: | --: | --: | --: |
| Residency | resident | resident | resident | SSD streaming |
| Planned memory | 89.30 GiB | 85.13 GiB | 95.96 GiB | 9.37 GiB locked + 83.00 GiB expert cache |
| KV at 262,144 | 8.33 GiB | 2.36 GiB | 2.92 GiB | in 10.4 GiB static buffers |
| Turn decode, mid session | 69.3 tok/s | 33.4 tok/s | 54.2 tok/s | 14.7 tok/s |
| Report decode, ~160k deep | 60.9 tok/s | 27.2 tok/s | 26.9 tok/s | 14.2 tok/s |
| tg128 / pp512, depth ~0 | 54.4 / 848 (no MTP) | 45.6 / 481 | 35.1 / 362 | 14.6 / 30 |
| Session prefill | 1,277 tok/s | 420 tok/s | 364 tok/s | 629 tok/s |
| 245,760-token cold prompt | 200 s | 657 s | 717 s | 296 s |
| AuditBench session, diagnostic | 10.83/h (7.99 canonical median without MTP) | 4.80/h | 4.56/h | 2.68/h |
| Interactive agentic use | yes, the pick | yes, slower, larger model | yes, with the tool-argument patch | yes, slow (SSD streaming) |

Qwen3.8 Flash Next and V4 Flash now serve 524,288; their deep-context
runs are in [524,288 context](#524288-context).

Speed JSON: Qwen `night/results/20261001T215057.822889+0000_ds4_qwen3-8-flash-next-q4_session.json`
(MTP) and `night/results/20261001T200439.042603+0000_ds4_qwen3-8-flash-next-q4_session.json`
(canonical, three samples); V4.1 Flash 1017
`20261019T204308.331989+0000_ds4_deepseek-v4-1-flash-q2_session.json` (12 of
17 calls streamed no reasoning); the others in `results-diskkv/`; cold-prompt
times from the `results/` session runs, which ran before disk KV.

## What the measurements established

- **Disk KV checkpoints are required.** ds4 cannot rewind its live state
  to a common prefix, and its DeepSeek renderer keeps tool-turn reasoning
  that clients drop, so without checkpoints every V4 Flash step
  re-prefilled the whole conversation: 1.21 sessions/h, cached fraction
  0.14, against 4.80 and 0.83 with them. Qwen gains less (7.19 to 10.28,
  one sample each) because ds4 keeps a Qwen-only end-of-prompt
  checkpoint.
- **Qwen's checkpoint misses by one token on early steps.** The prompt ends
  with `<think>` + `\n` (token 198); the resent history renders that turn
  as `<think>\n\n</think>`, tokenized `<think>` + `\n\n` (token 271), so
  the shared prefix stops one token short of the checkpoint. Disk
  checkpoints cover it.
- **One slot.** With two sessions active, ds4 slices one session's prefill
  into 128-token chunks between the other's decode steps: per-stream
  decode fell to 2-4 tok/s and prefill halved. Qwen 7.99 sessions/h at one
  stream against 4.94 at two; V4 Flash 1.67 against 1.51 aggregate.
  `DS4_SLOTS` stays for larger hosts.
- **MTP at exact sampling helps Qwen only.** Qwen: decode +28% mid
  session, +17% at the report. GLM: tool-request decode fell to about
  11 tok/s from 54. V4 Flash with DSpark: every decode stall (0.01-0.9
  tok/s, one 55-token tool call took 899 s) was inside a DSML tool-call
  block; 0.31 sessions/h.
- **Compressed attention keeps deep context cheap:** 2.4-8.3 GiB of KV at
  262,144 tokens beside 70-90 GiB of weights.
- **SSD streaming runs V4.1 on 128 GB** at about half of V4 Flash's decode;
  its tables read from the GGUF on every token, so speed depends on the
  SSD.

## 524,288 context

The tables above ran at 262,144. The Qwen and V4 Flash configs now serve
524,288, rechecked 2026-10-13 on the same host and pin from uncommitted
changes (`publishable: false`, one sample each). Deep sessions are
exploratory `AUDIT_BENCH_CONV_MAX_STEPS=50` at one stream.

### Qwen3.8 Flash Next, static YaRN factor 2

- **Deep session:** complete, the report decoded from 444,683 prompt tokens to its
  own stop, recalled 50 of 50 findings, no truncated or unreasoned calls;
  4.18 sessions/h, prefill 1,196 tok/s, turn decode 63.2/58.6/62.0, report
  57.0 tok/s, cached 0.935. A 491,538-token cold prompt took 427 s.
  `results/20261013T175206.079488+0000_ds4_qwen3-8-flash-next-q4-512k_session.json`.
- **Memory:** KV 16.66 GiB (raw 13.01 + compressed 3.66) + buffers
  15.24 GiB + model 69.73 GiB = 101.63 GiB planned; pressure stayed normal.

### DeepSeek V4 Flash and GLM 5.3 Flash

Both are trained to 1,048,576, so they need no YaRN. Above 393,216 ds4
stops downgrading `reasoning_effort` max to high; traced requests rendered
V4's max-effort prefix and GLM's "Reasoning Effort: Max".

- **V4 Flash deep session,** twice: both complete, the report from 447,366
  prompt tokens recalling 50 of 50 findings.

  | Checkpoint budget | Wall | Sessions/h | Cached | Report: restored from, first token | Prefill | Turn decode first/mid/last | Report decode |
  | --: | --: | --: | --: | -- | --: | -- | --: |
  | 32 GiB (2026-10-13) | 5.0 h | 0.20 | 0.594 | 102,400, 1,478 s | 280 tok/s | 38.0/24.9/18.6 | 17.7 |
  | 128 GiB (2026-10-14, the config) | 2.2 h | 0.45 | 0.854 | 245,760, 1,018 s | 232 tok/s | 38.9/25.0/18.6 | 17.6 |

  The budget sets how deep the waypoints survive, not whether they do.
  V4's live state misses every step (the renderer keeps reasoning that
  clients drop), ds4 saves each diverged live state as an `evict`
  checkpoint (38 in the second run, 4.8-5.8 GiB each at depth), and its
  eviction score doubles for such anchors, so a full budget evicts the
  mid-prompt waypoints first. From about 245k every step restored the
  245,760 waypoint. The 491,518-token cold prompt that precedes the
  session filled part of the budget both times (1,953 s, 252 tok/s).
  `results/20261013T191613.869606+0000_ds4_deepseek-v4-flash-q2_session.json`,
  and from a clean tree `20261014T090808.397409+0000_ds4_deepseek-v4-flash-q2_session.json`.
- **GLM 5.3 deep session:** incomplete; the report from 445,103 prompt
  tokens recalled 0 of 50 findings in 1,989 characters, and 48 of 51 calls
  streamed no reasoning, at cached 0.963. GLM stays at 262,144, where the
  16-step session recalled 16 of 16.
  `results/20261014T012312.788040+0000_ds4_glm5-3-flash-q2_session.json`.
- **Memory planned at 524,288:** V4 Flash 89.13 GiB (85.13 at 262,144),
  GLM 98.88 GiB (95.96).

### GLM 5.3 Flash with a reasoning limit (2026-12-22)

M5 Max, ds4 `3ac9b79`, GLM 5.3 Flash Q2, 524,288 context, declared
sampling, AuditBench v4 and Capability Check v3. It replaces the 262,144
setting above.

- **Defect:** the model loops in its reasoning until the output limit,
  mostly on vulnerability cases where the right answer is an empty list.
  It passed two of seven checks at high effort and 262,144.
- **Max effort is not the fix.** The check failed with 15 of 19 clean and
  stopped after 11 of 28 vulnerability cases: three runaways, two of them
  on cases that never ran away at high effort, and one format failure.
  Selection answers averaged 66,000 tokens, up to 99,559.
- **Presence penalty 1.0** at high effort passed at the floor, 33 of 36
  clean and +0.50. Nothing ran away, but three answers broke their format.
- **Reasoning limit 32,768** at high effort passed with 36 of 36 clean and
  +0.86. The limit closed one answer, which was then correct. That build
  closed the reasoning at 98,304 tokens before the output limit; every
  request that could reach it had a 131,072-token limit, so the served
  `--think-budget-tokens 32768` closes at the same token.
  The canonical session on that build completed 12 of 12 and never reached
  the limit.
- **Deep session,** 50 steps at max effort without the limit, twice: both
  complete, the reports from 445,582 and 445,802 prompt tokens recalled 50
  of 50 findings, 1,672 s and 1,568 s, cached 0.960 and 0.963.
- **Prefix reuse:** a thinking tool loop to 12,000 tokens re-prefilled
  nothing when the client resent `reasoning_content`; without it five of
  six follow-up turns did. Checkpoints do not cover this at depth: a
  growing conversation stored none past 65,536 tokens, because ds4 saves
  only at exact multiples of the spacing and prefill chunks count from the
  end of the live prompt.
