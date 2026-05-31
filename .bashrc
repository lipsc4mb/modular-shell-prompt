# shellcheck shell=bash

# Entry point: locate modules relative to this file, then install one hook.
# The hook is idempotent so repeated sourcing does not stack refreshes.

_prompt_root() {
    if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
        cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd
    else
        printf '%s\n' "${HOME}/.config/bash-prompt"
    fi
}

PROMPT_ROOT="$(_prompt_root)"
PROMPT_MODULE_DIR="${PROMPT_ROOT}/prompt"

if [[ ! -d "${PROMPT_MODULE_DIR}" ]]; then
    printf 'bash-prompt: missing module directory: %s\n' "${PROMPT_MODULE_DIR}" >&2
    return 0
fi

# shellcheck source=prompt/core.bash
source "${PROMPT_MODULE_DIR}/core.bash"
# shellcheck source=prompt/git.bash
source "${PROMPT_MODULE_DIR}/git.bash"
# shellcheck source=prompt/exit.bash
source "${PROMPT_MODULE_DIR}/exit.bash"

case "${PROMPT_COMMAND:-}" in
    *_prompt_refresh*) ;;
    "") PROMPT_COMMAND="_prompt_refresh" ;;
    *) PROMPT_COMMAND="_prompt_refresh;${PROMPT_COMMAND}" ;;
esac
