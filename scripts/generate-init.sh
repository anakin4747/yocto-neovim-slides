#!/usr/bin/env bash

ME=$0

die() {
    printf "\033[31m${ME}: error: %s\033[0m\n" "$*" >&2
    exit 1
}

log() {
    printf "\033[32m${ME}: %s\033[0m\n" "$*"
}

usage() {
    printf 'usage: %s [--readme FILE] [--output FILE] [--watch]\n' "$ME"
}

check_command() {
    local command_name=$1

    if ! command -v "$command_name" >/dev/null 2>&1; then
        die "required command not found: $command_name"
    fi
}

tmp_file=''

cleanup() {
    if [ -n "$tmp_file" ] && [ -f "$tmp_file" ]; then
        rm -f "$tmp_file"
    fi
}

trap cleanup EXIT
trap 'exit 0' INT TERM

generate() {
    log "generating $output_file from $readme_file"

    if ! tmp_file=$(mktemp "${output_file}.XXXXXX"); then
        die "creating temporary output file failed"
    fi

    if ! awk '
        /^```lua[[:space:]]*$/ {
            in_lua = 1
            if (blocks > 0) {
                print ""
            }
            blocks++
            next
        }
        in_lua && /^```[[:space:]]*$/ {
            in_lua = 0
            next
        }
        in_lua {
            print
        }
        END {
            if (in_lua || blocks == 0) {
                exit 1
            }
        }
    ' "$readme_file" > "$tmp_file"; then
        die "extracting lua code blocks failed"
    fi

    if ! mv "$tmp_file" "$output_file"; then
        die "writing $output_file failed"
    fi

    tmp_file=''
    log "generating $output_file from $readme_file succeeded"
}

watch_readme() {
    local last_mtime
    local current_mtime

    log "watching $readme_file"
    if ! last_mtime=$(stat -c %Y "$readme_file"); then
        die "watching $readme_file failed"
    fi
    log "watching $readme_file succeeded"

    while true; do
        if ! sleep 1; then
            die "watching $readme_file failed"
        fi

        if ! current_mtime=$(stat -c %Y "$readme_file"); then
            die "watching $readme_file failed"
        fi

        if [ "$current_mtime" != "$last_mtime" ]; then
            generate
            last_mtime=$current_mtime
        fi
    done
}

watch=0
readme_file=''
output_file=''

while [ "$#" -gt 0 ]; do
    case "$1" in
        --readme)
            shift
            if [ "$#" -eq 0 ]; then
                usage >&2
                exit 1
            fi
            readme_file=$1
            ;;
        --output)
            shift
            if [ "$#" -eq 0 ]; then
                usage >&2
                exit 1
            fi
            output_file=$1
            ;;
        --watch)
            watch=1
            ;;
        --help)
            usage
            exit 0
            ;;
        *)
            usage >&2
            exit 1
            ;;
    esac
    shift
done

log "checking required commands"
check_command awk
check_command dirname
check_command mktemp
check_command mv
check_command rm
check_command sleep
check_command stat
log "checking required commands succeeded"

log "resolving repository root"
if ! script_dir=$(CDPATH='' cd -- "$(dirname -- "$ME")" && pwd -P); then
    die "resolving repository root failed"
fi
if ! repo_root=$(CDPATH='' cd -- "$script_dir/.." && pwd -P); then
    die "resolving repository root failed"
fi
log "resolving repository root succeeded"

: "${readme_file:=$repo_root/README.md}"
: "${output_file:=$repo_root/examples/init.lua}"

if [ ! -f "$readme_file" ]; then
    die "not found: $readme_file"
fi

log "resolving output directory"
if ! output_dir=$(dirname -- "$output_file"); then
    die "resolving output directory failed"
fi
log "resolving output directory succeeded"

if [ ! -d "$output_dir" ]; then
    die "not found: $output_dir"
fi

generate

if [ "$watch" -eq 1 ]; then
    watch_readme
fi
