#!/usr/bin/env bash
set -euo pipefail

# Exercises the prompt modules without touching the user's shell state.

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../prompt/core.bash
source "${ROOT}/prompt/core.bash"
# shellcheck source=../prompt/git.bash
source "${ROOT}/prompt/git.bash"
# shellcheck source=../prompt/exit.bash
source "${ROOT}/prompt/exit.bash"

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

assert_contains() {
    local haystack="$1"
    local needle="$2"
    local label="$3"
    case "${haystack}" in
        *"${needle}"*) ;;
        *) fail "${label}" ;;
    esac
}

assert_not_contains() {
    local haystack="$1"
    local needle="$2"
    local label="$3"
    case "${haystack}" in
        *"${needle}"*) fail "${label}" ;;
        *) ;;
    esac
}

test_color_wraps() {
    local sample
    sample="$(_prompt_color 36)branch$(_prompt_color 0)"
    assert_contains "${sample}" "branch" "color sample"
}

test_join_skips_empty() {
    local joined
    joined="$(_prompt_join "git " "" "exit ")"
    if [[ "${joined}" != "git exit " ]]; then
        fail "join should skip empty parts"
    fi
}

test_reset_state() {
    _PROMPT_GIT="branch"
    _PROMPT_EXIT="[1]"
    _prompt_reset_state
    if [[ -n "${_PROMPT_GIT}${_PROMPT_EXIT}" ]]; then
        fail "reset should clear prompt state"
    fi
}

test_exit_clean() {
    _prompt_exit_segment 0
    if [[ -n "${_PROMPT_EXIT}" ]]; then
        fail "clean exit segment should be empty"
    fi
}

test_exit_code() {
    _prompt_exit_segment 7
    assert_contains "${_PROMPT_EXIT}" "[7]" "exit code segment"
}

test_exit_signal() {
    _prompt_exit_segment 130
    assert_contains "${_PROMPT_EXIT}" "signal 2" "signal segment"
}

test_git_branch_and_dirty() {
    if ! command -v git >/dev/null 2>&1; then
        printf 'skip: git not installed\n'
        return 0
    fi

    local tmp
    tmp="$(mktemp -d)"
    (
        cd "${tmp}"
        git init -q
        git checkout -q -b feature/demo 2>/dev/null || true
        _prompt_git_segment
        assert_contains "${_PROMPT_GIT}" "feature/demo" "git branch segment"
        assert_not_contains "${_PROMPT_GIT}" "*" "clean marker"
        touch "${tmp}/payload.json"
        _prompt_git_segment
        assert_contains "${_PROMPT_GIT}" "*" "dirty marker"
    )
    rm -rf "${tmp}"
}

test_git_outside_repo() {
    local tmp
    tmp="$(mktemp -d)"
    (
        cd "${tmp}"
        _prompt_git_segment
        if [[ -n "${_PROMPT_GIT}" ]]; then
            fail "git segment should be empty outside a repository"
        fi
    )
    rm -rf "${tmp}"
}

test_color_wraps
test_join_skips_empty
test_reset_state
test_exit_clean
test_exit_code
test_exit_signal
test_git_branch_and_dirty
test_git_outside_repo

printf 'ok: prompt modules\n'
