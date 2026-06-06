# shellcheck shell=bash

# Resolve the branch from git itself; fall back to a short hash for detached HEAD.

_prompt_git_branch() {
    local branch
    branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null)" || {
        branch="$(git rev-parse --short HEAD 2>/dev/null)" || return 1
    }
    if [[ -z "${branch}" ]]; then
        return 1
    fi
    printf '%s' "${branch}"
}

_prompt_git_dirty() {
    [[ -n "$(git status --porcelain 2>/dev/null)" ]]
}

_prompt_git_segment() {
    _PROMPT_GIT=""

    if ! command -v git >/dev/null 2>&1; then
        return 0
    fi

    if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        return 0
    fi

    local branch
    if ! branch="$(_prompt_git_branch)"; then
        return 0
    fi

    local marker=""
    local color="${_PROMPT_CYAN}"

    if _prompt_git_dirty; then
        marker="*"
        color="${_PROMPT_YELLOW}"
    fi

    _PROMPT_GIT="${color}${branch}${marker}${_PROMPT_RESET} "
}
