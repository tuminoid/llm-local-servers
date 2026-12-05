# Contributing

This repository takes issues, not pull requests. Every change here has to
be measured on hardware the maintainer owns and run through the full
server lifecycle (see [AGENTS.md](AGENTS.md)), so a pull request would be
redone rather than merged. An issue with good evidence is the contribution.

## What helps most

- **Results from your Mac.** Run a profile's Capability Check and
  AuditBench session (`make <runtime>-capability` and `make <runtime>-bench`
  with `MODEL=<config>`) and attach the retained JSON files. Each file
  records the hardware, the runtime and harness versions, the model
  identity and the repository commit, so it stands as evidence on its own.
  Say whether anything else ran during the measurement.
- **A bug.** Name the `make` command, the model config, the runtime version
  from `make <runtime>-status`, macOS and the hardware, and paste the
  relevant part of the server log (`~/.local/state/<runtime>/`). Remove
  anything private first: logs can hold prompt excerpts.
- **A model or runtime to consider.** Link the exact artifact (Hugging Face
  repository and revision, or registry tag) and say why it fits the
  workload in [AGENTS.md](AGENTS.md#mission): deep-context agentic tool
  loops. Benchmark claims from a model card are welcome as context, not as
  evidence.
- **A documentation gap.** Quote the passage and what you expected to find.

## Security

Report a vulnerability in this repository privately through GitHub's
"Report a vulnerability" on the Security tab, not in a public issue. A
malicious or compromised model artifact counts: see
[docs/SAFETY.md](docs/SAFETY.md). Upstream runtime bugs belong to their
projects.
