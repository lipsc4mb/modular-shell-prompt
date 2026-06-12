# shellcheck shell=bash

# Render non-zero exit codes; values above 128 are reported as signals.

_prompt_exit_label() {
    local status="${1:-0}"
    if (( status > 128 )); then
        printf 'signal %d' "$((status - 128))"
    else
        printf '%d' "${status}"
    fi
}

_prompt_exit_segment() {
    local status="${1:-0}"
    _PROMPT_EXIT=""

    if [[ "${status}" -eq 0 ]]; then
        return 0
    fi

    local label
    label="$(_prompt_exit_label "${status}")"
    _PROMPT_EXIT="${_PROMPT_RED}[${label}]${_PROMPT_RESET} "
}
