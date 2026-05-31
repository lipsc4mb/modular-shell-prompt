# shellcheck shell=bash

# Shared colors and prompt assembly. Modules write _PROMPT_GIT/_PROMPT_EXIT.

_prompt_color() {
    local code="${1:-0}"
    printf '\001\e[%sm\002' "${code}"
}

_prompt_join() {
    local result=""
    local part
    for part in "$@"; do
        if [[ -z "${part}" ]]; then
            continue
        fi
        result="${result}${part}"
    done
    printf '%s' "${result}"
}

_PROMPT_RESET="$(_prompt_color 0)"
_PROMPT_DIM="$(_prompt_color 2)"
_PROMPT_CYAN="$(_prompt_color 36)"
_PROMPT_GREEN="$(_prompt_color 32)"
_PROMPT_YELLOW="$(_prompt_color 33)"
_PROMPT_RED="$(_prompt_color 31)"

_prompt_reset_state() {
    _PROMPT_GIT=""
    _PROMPT_EXIT=""
}

_prompt_refresh() {
    local status=$?
    _prompt_reset_state
    _prompt_git_segment
    _prompt_exit_segment "${status}"
    PS1="$(_prompt_join "${_PROMPT_GIT}" "${_PROMPT_EXIT}") \w \\$ "
}
