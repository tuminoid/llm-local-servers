#!/usr/bin/env bash
#
# Stop the pidfile-owned Ollama process group and verify it is gone.
#
# shellcheck disable=SC2154  # OLLAMA_* paths come from sourced lib.sh.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh disable=SC1091
source "${SCRIPT_DIR}/lib.sh"

pid="$(ollama_pid)"
if [[ -z "${pid}" ]]; then
    printf 'not running\n'
    exit 0
fi

pgid="$(ps -o pgid= -p "${pid}" | tr -d '[:space:]')"
if [[ "${pgid}" != "${pid}" ]]; then
    printf 'error: pid %s is not the expected session leader; refusing group signal\n' \
        "${pid}" >&2
    exit 1
fi

printf 'stopping pid %s (process group %s)\n' "${pid}" "${pgid}"
kill -TERM -- "-${pgid}" 2> /dev/null || true

for _ in $(seq 1 30); do
    sleep 1
    kill -0 -- "-${pgid}" 2> /dev/null || break
done

if kill -0 -- "-${pgid}" 2> /dev/null; then
    printf 'still alive after SIGTERM; sending SIGKILL to process group %s\n' \
        "${pgid}" >&2
    kill -KILL -- "-${pgid}" 2> /dev/null || true
    sleep 3
fi

if kill -0 -- "-${pgid}" 2> /dev/null; then
    printf 'error: process group %s survived SIGKILL\n' "${pgid}" >&2
    exit 1
fi

# Empty rather than recursively cleaning state: the next run overwrites both.
: > "${OLLAMA_PIDFILE}"
# Unified memory is owned by the process group, so the verified-empty group
# above is the release proof.
printf 'stopped (process group %s empty; unified memory released with it)\n' \
    "${pgid}"

: > "${OLLAMA_LOG}"
