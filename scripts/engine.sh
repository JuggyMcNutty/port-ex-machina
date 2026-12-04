#!/usr/bin/env bash
# The engine: DXEngine, our hard fork of dpjudas/SurrealEngine, cloned
# beside this repository in DXEngine/ on its main branch. ENGINE-PIN.txt
# (repo, branch, commit) names the one commit of main this workspace builds;
# a port whose engine is a branch of its own has a line of its own (port,
# branch, commit), the branch a worktree of the clone beside it,
# DXEngine-<branch>/.
#
#   scripts/engine.sh fetch                   clone the engine at the pin, and each port's branch (if absent)
#   scripts/engine.sh build <port>            build/<port>/engine from the port's engine.cmake
#   scripts/engine.sh check                   the clone and each branch's worktree at their pins
#   scripts/engine.sh status                  the pins, and what a branch has not merged of main
#   scripts/engine.sh pin [<port>]            write main's HEAD, or the port's branch's, to ENGINE-PIN.txt
#
# The engine's own tools -- the profiling hooks, the harness -- are in its
# tools/, and how it is kept is its docs/ENGINE.md: nothing is merged from
# Surreal Engine (dpjudas/SurrealEngine); a port's branch merges main.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

ENGINE_DIR="${ENGINE_DIR:-$DX_ENGINE}"
PIN_FILE="$DX_WORKSPACE/ENGINE-PIN.txt"

[ -f "$PIN_FILE" ] || die "no ENGINE-PIN.txt at the repository root"
pinned() { awk -v k="$1" '$1 == k { print $2 }' "$PIN_FILE"; }
REPO_URL="$(pinned repo)"
BRANCH="$(pinned branch)"
# The ports whose engine is a branch of its own, and each one's branch and commit.
branch_ports() { awk '$1 == "port" { print $2 }' "$PIN_FILE"; }
port_branch() { awk -v p="$1" '$1 == "port" && $2 == p { print $3 }' "$PIN_FILE"; }
port_commit() { awk -v p="$1" '$1 == "port" && $2 == p { print $4 }' "$PIN_FILE"; }

usage() { sed -n '2,17p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 2; }
eng() { git -C "$ENGINE_DIR" "$@"; }

need_clone() { [ -d "$ENGINE_DIR/.git" ] || die "no engine clone -- scripts/engine.sh fetch"; }

cmd_fetch() {
    if [ -d "$ENGINE_DIR/.git" ]; then
        say "engine clone present: $ENGINE_DIR"
    else
        mkdir -p "$(dirname "$ENGINE_DIR")"
        git clone --branch "$BRANCH" "$REPO_URL" "$ENGINE_DIR"
        eng checkout -q -B "$BRANCH" "$(pinned commit)"
        dx_git_identity "$ENGINE_DIR"
        say "engine ready: $ENGINE_DIR ($BRANCH at $(eng rev-parse --short HEAD))"
    fi
    # A port's branch: a worktree beside the clone, linked by relative paths
    # so the parent folder can move (git 2.48 and later; an older git ignores it).
    local p b wt
    for p in $(branch_ports); do
        b="$(port_branch "$p")"
        wt="$DX_ROOT/DXEngine-$b"
        [ ! -e "$wt/.git" ] || { say "engine branch present: DXEngine-$b"; continue; }
        eng config worktree.useRelativePaths true
        eng fetch --quiet origin "$b"
        eng worktree add -q -B "$b" "$wt" "$(port_commit "$p")"
        git -C "$wt" branch -q --set-upstream-to "origin/$b"
        say "DXEngine-$b ready ($(git -C "$wt" rev-parse --short HEAD))"
    done
}

# Cross builds need a zipdir that runs here: it packs the resource zip at
# build time.
host_zipdir() {
    local tools="$DX_ROOT/build/host-tools"
    if [ ! -x "$tools/zipdir" ]; then
        say "building a host zipdir ..."
        cmake -S "$ENGINE_DIR" -B "$tools/engine" -DCMAKE_BUILD_TYPE=Release >/dev/null
        cmake --build "$tools/engine" --target zipdir -j"$(nproc)" >/dev/null
        cp "$tools/engine/zipdir" "$tools/zipdir"
    fi
    printf '%s\n' "$tools/zipdir"
}

cmd_build() {
    local port="${1:-}"
    [ -n "$port" ] || die "which port?"
    # The port's files are on its launcher branch (scripts/launcher.sh fetch).
    local src="$DX_LAUNCHER/$port"
    local pdir="$src/ports/$port"
    local cfg="$pdir/engine.cmake"
    [ -f "$pdir/port.sh" ] || die "no port '$port' in deusex-launcher/$port -- scripts/launcher.sh fetch"
    # port.sh decides whether the engine builds for this port on this machine,
    # and names the build's files (dx.sh's defaults otherwise).
    local ships files
    read -r ships files < <(PORT_ENGINE=0; PORT_ENGINE_FILES="DXEngine DXEngine.pk3"
                            . "$pdir/port.sh"; echo "$PORT_ENGINE $PORT_ENGINE_FILES")
    [ "$ships" = 1 ] && [ -f "$cfg" ] || die "port $port does not build the engine here -- see its ports/$port/README.md"
    local edir; edir="$(dx_engine_dir "$port")"
    [ "$edir" != "$DX_ENGINE" ] || edir="$ENGINE_DIR"   # main's: ENGINE_DIR's, where it names another
    [ -e "$edir/.git" ] || die "no engine checkout ${edir##*/} -- scripts/engine.sh fetch"
    local bdir="$DX_ROOT/build/$port/engine" extra=()
    if grep -q 'CMAKE_TOOLCHAIN_FILE' "$cfg"; then
        extra+=("-DZIPDIR_EXECUTABLE=$(host_zipdir)")
    fi
    cmake -S "$edir" -B "$bdir" -C "$cfg" "${extra[@]}"
    cmake --build "$bdir" --target DXEngine -j"$(nproc)"
    # Its programs and libraries held to the port's ABI (dx_abi_args).
    local abi f bins=()
    abi="$(dx_abi_args "$pdir/port.cmake")"
    if [ -n "$abi" ]; then
        for f in $files; do
            case "$f" in *.pk3) ;; *) bins+=("$bdir/$f") ;; esac
        done
        # shellcheck disable=SC2086
        "$src/scripts/check-abi.sh" $abi "${bins[@]}"
    fi
}

# check_tree <worktree> <branch> <commit> <how to pin it>: the worktree is at
# the commit, on the branch.
check_tree() {
    local t="$1" b="$2" want="$3" how="$4" head rc=0 name
    name="${t##*/}"
    if ! git -C "$t" cat-file -e "$want^{commit}" 2>/dev/null; then
        echo "FAIL the pinned commit $want is not in $name -- git -C $t fetch origin" >&2
        return 1
    fi
    head="$(git -C "$t" rev-parse HEAD)"
    if [ "$head" = "$want" ]; then
        echo "OK   $name is at its pin: $(git -C "$t" log -1 --format='%h %s')"
    else
        echo "FAIL $name is not at its pin" >&2
        echo "     pinned $(git -C "$t" log -1 --format='%h %s' "$want")" >&2
        echo "     HEAD   $(git -C "$t" log -1 --format='%h %s' "$head")" >&2
        if git -C "$t" merge-base --is-ancestor "$want" "$head" 2>/dev/null; then
            echo "     HEAD is $(git -C "$t" rev-list --count "$want..$head") commits past the pin -- $how records it" >&2
        fi
        rc=1
    fi
    if [ "$(git -C "$t" rev-parse --abbrev-ref HEAD)" != "$b" ]; then
        echo "FAIL $name is not on $b" >&2
        rc=1
    fi
    local dirty
    dirty=$(git -C "$t" status --porcelain --untracked-files=no)
    [ -z "$dirty" ] || say "note: uncommitted changes in $name:"$'\n'"$dirty"
    return "$rc"
}

# The worktrees of engine branches no port line names yet: the clone's own,
# not a folder of that name that is another repository's.
unpinned_branches() {
    local d b
    for d in "$DX_ROOT"/DXEngine-*/; do
        d="${d%/}"
        dx_engine_worktree "$d" "$ENGINE_DIR" || continue
        b="${d##*/DXEngine-}"
        [ -n "$(awk -v b="$b" '$1 == "port" && $3 == b' "$PIN_FILE")" ] || printf '%s\n' "$b"
    done
}

cmd_check() {
    need_clone
    local rc=0 p b
    check_tree "$ENGINE_DIR" "$BRANCH" "$(pinned commit)" "scripts/engine.sh pin" || rc=1
    for p in $(branch_ports); do
        b="$(port_branch "$p")"
        if [ ! -e "$DX_ROOT/DXEngine-$b/.git" ]; then
            echo "FAIL DXEngine-$b is missing -- scripts/engine.sh fetch" >&2
            rc=1
            continue
        fi
        check_tree "$DX_ROOT/DXEngine-$b" "$b" "$(port_commit "$p")" "scripts/engine.sh pin $p" || rc=1
    done
    for b in $(unpinned_branches); do
        say "note: DXEngine-$b is not pinned (its port builds it, with a warning)"
    done
    return "$rc"
}

oneline() { eng log -1 --format='%h  %cs  %s' "$1"; }

cmd_status() {
    need_clone
    eng fetch --quiet origin
    local want
    want="$(pinned commit)"
    printf 'pinned    %s\n' "$(oneline "$want")"
    printf 'engine    %s  (origin/%s)\n' "$(oneline "origin/$BRANCH")" "$BRANCH"
    if [ "$(eng rev-parse HEAD)" = "$(eng rev-parse "$want^{commit}")" ]; then
        echo "the clone is at the pin"
    else
        echo "the clone is not at the pin -- scripts/engine.sh check"
    fi
    # A port's branch takes main by merging it: what main has that the
    # branch's pin has not merged is a merge due.
    local p b c n
    for p in $(branch_ports); do
        b="$(port_branch "$p")"
        c="$(port_commit "$p")"
        printf '%-9s %s  (port %s)\n' "$b" "$(oneline "$c")" "$p"
        if ! eng rev-parse -q --verify "$c^{commit}" >/dev/null; then
            echo "          its pin is not in the clone -- scripts/engine.sh fetch"
            continue
        fi
        if eng rev-parse -q --verify "origin/$b" >/dev/null; then
            n=$(eng rev-list --count "$c..origin/$b")
            [ "$n" = 0 ] || echo "          $n newer commit(s) on origin/$b -- scripts/engine.sh pin $p"
        fi
        n=$(eng rev-list --count "$c..origin/$BRANCH")
        [ "$n" = 0 ] || echo "          $n commit(s) of origin/$BRANCH not merged into it"
    done
    for b in $(unpinned_branches); do
        if ! eng rev-parse -q --verify "refs/heads/$b" >/dev/null; then
            printf '%-9s (no such branch in the clone: DXEngine-%s is on another)\n' "$b" "$b"
            continue
        fi
        printf '%-9s %s  (not pinned)\n' "$b" "$(oneline "refs/heads/$b")"
        n=$(eng rev-list --count "refs/heads/$b..origin/$BRANCH")
        [ "$n" = 0 ] || echo "          $n commit(s) of origin/$BRANCH not merged into it"
    done
}

# The pin moves only to a commit the engine's repository has: a pin no one can
# fetch would break every other clone's cold start.
cmd_pin() {
    need_clone
    local port="${1:-}" t b
    if [ -z "$port" ]; then
        t="$ENGINE_DIR" b="$BRANCH"
    else
        b="$(port_branch "$port")"
        [ -n "$b" ] || b="$port"           # a branch's first pin: named after its port
        t="$DX_ROOT/DXEngine-$b"
        [ -e "$t/.git" ] || die "no DXEngine-$b -- scripts/engine.sh fetch"
        dx_engine_worktree "$t" "$ENGINE_DIR" || die "DXEngine-$b is no worktree of the engine's clone $ENGINE_DIR"
    fi
    local name="${t##*/}"
    [ "$(git -C "$t" rev-parse --abbrev-ref HEAD)" = "$b" ] || die "$name is not on $b"
    [ -z "$(git -C "$t" status --porcelain --untracked-files=no)" ] ||
        die "uncommitted changes in $name -- commit them (or tools/perf/perf.sh off) first"
    ! git -C "$t" grep -q 'TEMPORARY DEBUG TOOL' "$b" -- DXEngine 2>/dev/null ||
        die "TEMPORARY DEBUG TOOL hooks are committed on $b -- remove them before pinning"
    local head; head="$(git -C "$t" rev-parse HEAD)"
    git -C "$t" fetch --quiet origin
    git -C "$t" merge-base --is-ancestor "$head" "origin/$b" 2>/dev/null ||
        die "$name's HEAD is not on origin/$b -- push it first, or fetch cannot reproduce this pin"
    local main_commit p c lines=""
    main_commit="$(pinned commit)"
    [ -n "$port" ] || main_commit="$head"
    # A port's branch merges main at each pin (docs/PORTING.md, an engine
    # branch): one without main's pinned commit is refused; pinning main
    # past a branch's pin says which branches it leaves behind.
    if [ -n "$port" ]; then
        git -C "$t" merge-base --is-ancestor "$main_commit" "$head" 2>/dev/null ||
            die "$name's HEAD has not merged main's pin ${main_commit:0:8} -- merge main into $b first"
    else
        for p in $(branch_ports); do
            c="$(port_commit "$p")"
            git -C "$t" merge-base --is-ancestor "$main_commit" "$c" 2>/dev/null ||
                say "warning: $(port_branch "$p")'s pin ${c:0:8} (port $p) has not merged ${main_commit:0:8} -- merge main into it, then scripts/engine.sh pin $p"
        done
    fi
    for p in $(branch_ports); do
        [ "$p" = "$port" ] && continue
        lines+="$(printf 'port    %-16s %-16s %s' "$p" "$(port_branch "$p")" "$(port_commit "$p")")"$'\n'
    done
    [ -z "$port" ] || lines+="$(printf 'port    %-16s %-16s %s' "$port" "$b" "$head")"$'\n'
    {
        printf '# The engine this workspace builds: scripts/engine.sh fetch clones it, check\n'
        printf '# verifies it, pin (after pushing an engine commit) moves it. The engine'\''s docs/ENGINE.md.\n'
        printf 'repo    %s\n' "$REPO_URL"
        printf 'branch  %s\n' "$BRANCH"
        printf 'commit  %s\n' "$main_commit"
        if [ -n "$lines" ]; then
            printf '# A port whose engine is a branch of its own: the port, the branch, its commit;\n'
            printf '# the branch is checked out beside the clone, in DXEngine-<branch>/.\n'
            printf '%s' "$lines"
        fi
    } > "$PIN_FILE.part"
    mv "$PIN_FILE.part" "$PIN_FILE"
    say "pinned $b at $(git -C "$t" log -1 --format='%h %s') -- commit ENGINE-PIN.txt with what depends on it"
}


cmd="${1:-}"; [ -n "$cmd" ] || usage; shift
case "$cmd" in
    fetch)  cmd_fetch ;;
    build)  cmd_build "$@" ;;
    check)  cmd_check ;;
    status) cmd_status ;;
    pin)    cmd_pin "$@" ;;
    -h|--help|help) usage ;;
    *)      die "unknown command '$cmd' (scripts/engine.sh help)" ;;
esac
