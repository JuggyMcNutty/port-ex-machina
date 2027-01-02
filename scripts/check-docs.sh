#!/usr/bin/env bash
# Docs drift guard for every repository of the workspace: each path a doc
# names must exist, and each link to a heading must find one -- in the doc's
# own repository, or in another's checkout here when the link goes there.
#
#   scripts/check-docs.sh [-v]
#
# The checkouts are the ones beside this repository
# (docs/DEVELOPMENT.md#the-repositories). The docs checked: this
# repository's; dx-reverse-info's; each branch of the launcher checked out
# in deusex-launcher/<branch>/; and DXEngine's own (its README and docs/,
# not its libraries' or the third-party code's), on main in DXEngine/ and on
# each port's branch checked out in DXEngine-<branch>/.
#
# In each doc, the `inline code` spans and the link targets -- markdown's, and
# an HTML tag's src and href, a screenshot's -- that look like
# relative paths (they contain a "/") must resolve against, in order: the
# doc's own directory; its checkout's root, src/, an engine checkout's
# DXEngine/, ports/*/packaging/ and ports/*/; then the workspace's -- the folder the repositories share (so
# DXEngine/..., gamefiles/... and reference/... resolve), this repository,
# the engine clone and its source folder (DXEngine/DXEngine), dx-reverse-info,
# gamefiles/ (the game install), deusex-launcher/ (so <branch>/... resolves),
# and each launcher checkout with its src/, ports/*/packaging/ and ports/*/.
# A code span's path:line is checked as its path. A link's target resolves
# against its doc's folder alone, as GitHub's do, with a "/" or without.
#
# A link to https://github.com/JuggyMcNutty/<repository>/(blob|tree)/<branch>/<path>
# must name a branch the workspace has -- main of port-ex-machina,
# dx-reverse-info and DXEngine, the engine branches ENGINE-PIN.txt pins,
# the launcher's main and the ports LAUNCHER-PIN.txt pins -- and a path
# that exists in that repository's checkout here: port-ex-machina at main is
# this one, dx-reverse-info and DXEngine at main are their clones, DXEngine at
# a port's branch is DXEngine-<branch>/, and the launcher at <branch> is
# deusex-launcher/<branch>/. The launcher's repository is dxlauncher on
# GitHub, its folder here deusex-launcher/: a link names it dxlauncher, or
# deusex-launcher, which GitHub redirects to it. A link to a commit of one of
# the four must name one its checkout has (the launcher's share one
# repository); one to a repository itself, to its issues, to a pull request,
# to its releases or to a file of its latest release, is taken as is, as is any link into another
# repository of the owner's (the DXController fork), which has no checkout
# here.
#
# A link with an #anchor to a markdown file (or to a heading of the doc itself)
# must name one of that file's headings, as GitHub makes their ids: lower case,
# punctuation dropped, spaces as "-", a repeated heading numbered -1, -2, ...
#
# The other checkouts, gamefiles/ and reference/ are not in this repository.
# When one is missing (a fresh clone), a path that resolves nowhere, or a link
# into a checkout that is absent, is counted as unverifiable rather than
# failed. The ALLOW list below names what exists only at run time, inside an
# archive, or on the device.
#
# AGENTS.md must exist: CLAUDE.md imports it into every agent session.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
ROOT="$DX_WORKSPACE"
verbose=0; [ "${1:-}" = "-v" ] && verbose=1
OWNER_URL="https://github.com/JuggyMcNutty"

# Paths that are correct but have nothing to resolve against here.
ALLOW=(
    '^System/(Running\.ini|DXE-DeusEx\.ini|DXE-User\.ini|DeusExLauncher\.log)$'  # created at run time
    '^Save/Current$'                  # the game's travel state, created at run time
    '^reference/original-wizard/$'    # the wizard's captures, made when dx-reverse-info's wizard-capture.sh runs
    '^System/(DeusEx|run-game\.sh|DXEngine|DXEngine\.pk3)$'  # main's launcher, while scripts/recreation.sh installs it
    '^build/'                         # build output
    '^licenses/'                      # the notices a Windows port's staging puts in its app
    '^deps/'                          # fetched toolchains and sysroots
    '^(Window|Launch|Core|Engine|DeusEx|DeusExText|Extension|ConSys|WinDrv)/Inc/' # SDK headers inside reference/ReleaseSDK1112f/Headers/DxHeaders.zip
    '^spruce/'                        # spruceOS on the device (/mnt/SDCARD/spruce/...)
    '^Roms/'                          # spruceOS's games folders on the device's card (/mnt/SDCARD/Roms/...)
    '^(App|Saves)/'                   # spruceOS's apps and saves on the device's card (/mnt/SDCARD/App/..., /mnt/SDCARD/Saves/...)
    '^ports/deusex(/|$)'              # the PortMaster package's folder in a device's ports folder
    '^deusex/'                        # the PortMaster package's folder, in DX-portmaster.zip or on a device
    '^(\./)?deusex\.aarch64$'         # the PortMaster package's launcher: deusex-launcher, renamed by its port.sh
    '^~/'                             # a player's home: the launchers' files in it
    '^\$(XDG_[A-Z_]+|DXL_HOME|HOME)/'  # the XDG folders and the homes the desktop launcher's files go in
)

ENGINE="$DX_ENGINE"
optional_missing=0
for r in "$ENGINE" "$DX_ROOT/gamefiles" "$DX_ROOT/reference" "$DX_RE" "$DX_LAUNCHER/main"; do
    [ -e "$r" ] || optional_missing=1
done

# The checkouts, as "dir repository branch".
checkouts=("$ROOT port-ex-machina main")
[ -d "$DX_RE/.git" ] && checkouts+=("$DX_RE dx-reverse-info main")
[ -d "$ENGINE/.git" ] && checkouts+=("$ENGINE DXEngine main")
for d in "$DX_ROOT"/DXEngine-*/; do
    d="${d%/}"
    # The clone's worktrees alone: a folder so named that is another
    # repository's is no engine branch
    if dx_engine_worktree "$d" "$ENGINE"; then checkouts+=("$d DXEngine ${d##*/DXEngine-}"); fi
done
for d in "$DX_LAUNCHER"/*/; do
    d="${d%/}"
    [ -e "$d/.git" ] && checkouts+=("$d deusex-launcher $(basename "$d")")
done

# The local checkout of <repository> at <branch>, if there is one.
checkout_of() {
    local c
    for c in "${checkouts[@]}"; do
        set -- $c
        if [ "$2" = "$REPO_Q" ] && [ "$3" = "$REF_Q" ]; then printf '%s\n' "$1"; return 0; fi
    done
    return 1
}

# The workspace's roots, after a doc's own: names relative to a port (as
# packaging/ or target.c) resolve in any launcher checkout's ports.
workspace=("$DX_ROOT" "$ROOT" "$ENGINE" "$ENGINE/DXEngine" "$DX_RE" "$DX_ROOT/gamefiles" "$DX_LAUNCHER")
for d in "$DX_LAUNCHER"/*/; do
    d="${d%/}"
    workspace+=("$d" "$d/src")
    for r in "$d"/ports/*/packaging "$d"/ports/*; do [ -d "$r" ] && workspace+=("$r"); done
done

# file:line:kind:token for every candidate, skipping fenced code blocks; kind
# is C for `code`, L for a link target.
extract() {
    awk '
        /^[[:space:]]*```/ { fence = !fence; next }
        fence { next }
        {
            line = $0
            while (match(line, /`[^`]+`/)) {
                print FILENAME ":" FNR ":C:" substr(line, RSTART + 1, RLENGTH - 2)
                line = substr(line, RSTART + RLENGTH)
            }
            line = $0
            while (match(line, /\]\([^)]+\)/)) {
                print FILENAME ":" FNR ":L:" substr(line, RSTART + 2, RLENGTH - 3)
                line = substr(line, RSTART + RLENGTH)
            }
            line = $0
            while (match(line, /(src|href)="[^"]+"/)) {
                t = substr(line, RSTART, RLENGTH)
                sub(/^[a-z]+="/, "", t); sub(/"$/, "", t)
                print FILENAME ":" FNR ":L:" t
                line = substr(line, RSTART + RLENGTH)
            }
        }' "$@"
}

# The heading ids GitHub gives one markdown file, one per line.
anchors_of() {
    awk '
        /^[[:space:]]*```/ { fence = !fence; next }
        fence { next }
        /^#+[ \t]/ {
            h = $0
            sub(/^#+[ \t]+/, "", h); sub(/[ \t]+$/, "", h)
            h = tolower(h)
            gsub(/[^a-z0-9 _-]/, "", h)
            gsub(/ /, "-", h)
            n = seen[h]++
            print (n ? h "-" n : h)
        }' "$1"
}

# Does <file> (a markdown file, or a directory's README) have heading <anchor>?
declare -A HEADINGS=()
has_heading() {
    local file="$1" anchor="$2"
    [[ "$file" == /* ]] || file="$PWD/$file"    # the cache spans checkouts
    [ -d "$file" ] && file="$file/README.md"
    case "$file" in *.md) ;; *) return 0 ;; esac
    [ -f "$file" ] || return 0              # a missing file is the path check's to report
    [ -n "${HEADINGS[$file]+x}" ] || HEADINGS[$file]="$(anchors_of "$file")"
    grep -qxF -- "$anchor" <<<"${HEADINGS[$file]}"
}

allowed() {
    local t="$1" re
    for re in "${ALLOW[@]}"; do [[ "$t" =~ $re ]] && return 0; done
    return 1
}

checked=0 anchors=0 urls=0 failed=0 unverifiable=0 ndocs=0
fail() { echo "$1" >&2; failed=$((failed + 1)); }

# The branches a link into one of our repositories may name: the ones the
# workspace builds. Any other fails, even with a leftover folder of its name.
LAUNCHER_BRANCHES=" main $(dx_ports | tr '\n' ' ')"
ENGINE_BRANCHES=" main $(awk '$1 == "port" { printf "%s ", $3 }' "$ROOT/ENGINE-PIN.txt")"
known_branch() {
    case "$1" in
        deusex-launcher) [[ "$LAUNCHER_BRANCHES" == *" $2 "* ]] ;;
        DXEngine) [[ "$ENGINE_BRANCHES" == *" $2 "* ]] ;;
        port-ex-machina|dx-reverse-info) [ "$2" = main ] ;;
        *) return 0 ;;                      # not a repository of the workspace
    esac
}

# A link into one of our repositories: 0 checked (and fine), 1 failed,
# 2 unverifiable (no checkout of it here), 3 not ours.
check_url() {
    local doc="$1" line="$2" url="$3" path="${3%%#*}" anchor=""
    [[ "$url" == *'#'* ]] && anchor="${url#*#}"
    [[ "$path" == "$OWNER_URL"/* ]] || return 3
    local rest="${path#"$OWNER_URL"/}" repo kind ref sub dir
    repo="${rest%%/*}"
    # The launcher's repository by its name on GitHub: its checkouts here are
    # deusex-launcher's
    [ "$repo" != dxlauncher ] || repo=deusex-launcher
    # Another repository of the owner's than the four (the DXController
    # fork): no checkout of it here, its links taken as is
    case "$repo" in
        port-ex-machina|DXEngine|dx-reverse-info|deusex-launcher) ;;
        *) return 3 ;;
    esac
    if [[ "$rest" =~ ^[^/]+/commit/([0-9a-f]+)$ ]]; then
        local sha="${BASH_REMATCH[1]}" clone=""
        case "$repo" in
            port-ex-machina) clone="$ROOT" ;;
            DXEngine) clone="$ENGINE" ;;
            dx-reverse-info) clone="$DX_RE" ;;
            deusex-launcher) clone="$DX_LAUNCHER/main" ;;   # its checkouts share one repository
        esac
        [ -n "$clone" ] && [ -e "$clone/.git" ] || return 2
        git -C "$clone" cat-file -e "$sha^{commit}" 2>/dev/null && return 0
        fail "NO COMMIT $doc:$line: $url"; return 1
    fi
    if [[ "$rest" =~ ^[^/]+(/issues|/pull/[0-9]+|/releases(/latest/download/[^/]+)?)?/?$ ]]; then
        return 0                            # the repository itself, its issues, releases, a latest file
    fi
    [[ "$rest" =~ ^[^/]+/(blob|tree)/([^/]+)/(.+)$ ]] || { fail "BAD LINK $doc:$line: $url"; return 1; }
    ref="${BASH_REMATCH[2]}"; sub="${BASH_REMATCH[3]}"
    known_branch "$repo" "$ref" || { fail "NO BRANCH $doc:$line: $url"; return 1; }
    REPO_Q="$repo" REF_Q="$ref"
    dir="$(checkout_of)" || return 2
    if [ ! -e "$dir/$sub" ]; then
        fail "MISSING $doc:$line: $url"; return 1
    fi
    if [ -n "$anchor" ]; then
        anchors=$((anchors + 1))
        has_heading "$dir/$sub" "$anchor" || { fail "NO HEADING $doc:$line: $url"; return 1; }
    fi
    return 0
}

for c in "${checkouts[@]}"; do
    set -- $c
    co="$1" repo="$2"
    where="${co#"$DX_ROOT"/}"
    cd "$co"
    # A checkout git cannot read (a worktree whose link went stale when the
    # folders moved) fails here: skipped, its docs would pass unchecked.
    pathspec=('*.md'); [ "$repo" = DXEngine ] && pathspec=(README.md 'docs/*.md')
    if ! list="$(git ls-files --cached --others --exclude-standard "${pathspec[@]}" 2>&1)"; then
        fail "UNREADABLE $where: ${list%%$'\n'*} -- git -C deusex-launcher/main worktree repair, for a moved worktree"
        continue
    fi
    mapfile -t docs <<< "$list"
    [ -n "$list" ] || docs=()
    [ ${#docs[@]} -gt 0 ] || continue
    ndocs=$((ndocs + ${#docs[@]}))
    roots=("$co")
    [ -d "$co/src" ] && roots+=("$co/src")
    # An engine branch's source folder, before main's (the workspace's)
    [ "$repo" = DXEngine ] && [ -d "$co/DXEngine" ] && roots+=("$co/DXEngine")
    for r in "$co"/ports/*/packaging "$co"/ports/*; do [ -d "$r" ] && roots+=("$r"); done
    roots+=("${workspace[@]}")

    while IFS= read -r rec; do
        doc="${rec%%:*}"; rest="${rec#*:}"; line="${rest%%:*}"; rest="${rest#*:}"
        kind="${rest%%:*}"; tok="${rest#*:}"
        tok="${tok%% *}"                   # `path args` -> path; [x](path "title") -> path
        label="$where/$doc"
        if [ "$kind" = L ] && [[ "$tok" == https://* ]]; then
            rc=0; check_url "$label" "$line" "$tok" || rc=$?
            case "$rc" in
                0) urls=$((urls + 1)); [ "$verbose" = 1 ] && echo "ok   $label:$line $tok" ;;
                2) unverifiable=$((unverifiable + 1)); [ "$verbose" = 1 ] && echo "skip $label:$line $tok" ;;
            esac
            continue
        fi
        if [ "$kind" = L ] && [[ "$tok" == *'#'* ]] && ! [[ "$tok" =~ ^[a-z]+: ]]; then
            anchors=$((anchors + 1))
            p="${tok%%#*}"
            if [ -z "$p" ]; then f="$doc"; else f="$(dirname "$doc")/$p"; fi
            if has_heading "$f" "${tok#*#}"; then
                [ "$verbose" = 1 ] && echo "ok   $label:$line $tok"
            else
                fail "NO HEADING $label:$line: $tok"
            fi
        fi
        tok="${tok%%#*}"                   # link anchors
        # A link resolves against its doc's folder, as GitHub's do, "/" or no.
        if [ "$kind" = L ] && [ -n "$tok" ] && [[ "$tok" != */* ]] && ! [[ "$tok" =~ ^[a-z]+: ]]; then
            checked=$((checked + 1))
            if [ -e "$co/$(dirname "$doc")/$tok" ]; then
                [ "$verbose" = 1 ] && echo "ok   $label:$line $tok"
            else
                fail "MISSING $label:$line: $tok"
            fi
            continue
        fi
        tok="${tok%%:[0-9]*}"              # path:line, path:line-line
        # Relative paths only: must contain "/" and a letter, and nothing that
        # makes it a URL, a command, a placeholder, a glob or an address.
        [[ "$tok" == */* ]] || continue
        [[ "$tok" =~ [A-Za-z] ]] || continue
        [[ "$tok" =~ ^(/|~|-|\.\./\.\./\.\.) ]] && continue
        [[ "$tok" =~ [][\<\>\*\$\{\}=:@\\\|\(\)\'\",\;] ]] && continue
        [[ "$tok" =~ ^[A-Za-z0-9_.+-]+(/[A-Za-z0-9_.+-]*)+$ ]] || continue
        allowed "$tok" && continue
        checked=$((checked + 1))
        ok=0
        docdir="$(dirname "$doc")"
        for base in "$co/$docdir" "${roots[@]}"; do
            if [ -e "$base/$tok" ]; then ok=1; break; fi
        done
        if [ "$ok" = 1 ]; then
            [ "$verbose" = 1 ] && echo "ok   $label:$line $tok"
        elif [ "$optional_missing" = 1 ]; then
            unverifiable=$((unverifiable + 1))
            [ "$verbose" = 1 ] && echo "skip $label:$line $tok (a checkout, gamefiles/ or reference/ absent)"
        else
            fail "MISSING $label:$line: $tok"
        fi
    done < <(extract "${docs[@]}")
done

[ -f "$ROOT/AGENTS.md" ] || fail "MISSING AGENTS.md: CLAUDE.md imports it"

summary="docs: $checked paths, $anchors anchors and $urls links between repositories checked in $ndocs files, $failed missing"
[ "$unverifiable" = 0 ] || summary="$summary, $unverifiable unverifiable (a checkout, gamefiles/ or reference/ absent)"
echo "$summary"
[ "$failed" = 0 ]
