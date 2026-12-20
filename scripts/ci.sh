#!/usr/bin/env bash
# GitHub's CI (docs/DEVELOPMENT.md#ci): the steps .github/workflows/ports.yml
# runs around scripts/dx.sh, each a command here so a run can be repeated on
# this machine.
#
#   scripts/ci.sh plan                       what a run builds, as GitHub output lines (CI_* below)
#   scripts/ci.sh link <port>                deps/ and gamefiles/ linked into deusex-launcher/<port>
#   scripts/ci.sh proton                     the pinned Proton where the Wine helpers look; prints its name
#   scripts/ci.sh warnings <log>             fails on a compiler or linker warning in our own code
#   scripts/ci.sh skips <log> [<test>]...    fails on a skipped test not named
#   scripts/ci.sh failed <log>               the tests that failed, as GitHub annotations
#   scripts/ci.sh package <port>             a staged port as the releases' files: DX-, DXEngine-, DXLauncher-<port>
#                                            (Android's DX-android.apk alone, the app one APK)
#                                            (PortMaster's DX-portmaster.zip alone, as PortMaster installs it)
#                                            (this repository's release takes DX-<port> alone)
#   scripts/ci.sh publish <dir>              the releases, of the files in <dir> (DX_CI_DRY=1: say what, publish nothing)
#   scripts/ci.sh notes                      before the pins' push: whether its release has RELEASE-NOTES.md of its own
#
# plan reads the caller's event from CI_PORTS (pins: the workspace's pinned
# set; all: every pinned port; a port; main: the recreation), CI_REPO,
# CI_EVENT, CI_REF, CI_SHA, CI_BEFORE (a push's previous commit, a pull
# request's base) and CI_BASE (the branch a pull request goes into, or the
# one run by hand; main where unset). The repositories are public: plan and
# publish read them over HTTPS, as RELEASES_TOKEN's owner where it is set,
# or on this machine as DX_OWNER_GIT names them (git@github.com:JuggyMcNutty,
# over SSH).
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

OWNER_URL="https://github.com/JuggyMcNutty"
OWNER_GIT="${DX_OWNER_GIT:-$OWNER_URL}"

usage() { sed -n '2,22p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 2; }

# What no build reads: the docs, and what is never built. Not the notices
# the apps carry (the engine's LICENSE.md, the launcher's THIRD-PARTY.md).
# Each repository's .github/workflows/build.yml filters its triggers the same
# way.
is_code() {   # <repository> <path>
    case "$1:$2" in
        DXEngine:LICENSE.md|dxlauncher:THIRD-PARTY.md) return 0 ;;
        *.md|*:docs/*) return 1 ;;
        port-ex-machina:LICENSE|port-ex-machina:tools/probes/*|port-ex-machina:scripts/check-docs.sh) return 1 ;;
        DXEngine:tools/dxcap/*|DXEngine:tools/dxcap.sh|DXEngine:tools/perf/*|DXEngine:tools/calcvel/*) return 1 ;;
        DXEngine:tools/host-tools.sh|DXEngine:tools/natives_audit.py) return 1 ;;
    esac
    return 0
}

# Git to one of the owner's repositories: as RELEASES_TOKEN's owner, when it
# is set.
owner_git() {
    if [ -n "${RELEASES_TOKEN:-}" ]; then
        git -c "http.https://github.com/.extraheader=AUTHORIZATION: basic $(printf 'x-access-token:%s' "$RELEASES_TOKEN" | base64 | tr -d '\n')" "$@"
    else
        git "$@"
    fi
}

engine_pin() { awk '$1 == "commit" { print $2 }'; }
launcher_pin() { awk -v p="$1" '$1 == "port" && $2 == p { print $3 }'; }
# A port whose engine is a branch of its own (ENGINE-PIN.txt's port lines):
# the ports, and one's branch and commit.
engine_branch_ports() { awk '$1 == "port" { print $2 }'; }
engine_port_branch() { awk -v p="$1" '$1 == "port" && $2 == p { print $3 }'; }
engine_port_pin() { awk -v p="$1" '$1 == "port" && $2 == p { print $4 }'; }

# code_between <repository> <old> <new>: whether code changed between two of
# its commits. A blobless bare clone has the trees git diff needs.
code_between() {
    local repo="$1" old="$2" new="$3" dir="$CI_TMP/$1.git" f
    [ -d "$dir" ] || owner_git clone -q --bare --filter=blob:none "$OWNER_GIT/$repo.git" "$dir"
    if ! git -C "$dir" cat-file -e "$old^{commit}" 2>/dev/null; then
        say "$repo: $old is gone from it -- building"
        return 0
    fi
    git -C "$dir" cat-file -e "$new^{commit}" 2>/dev/null || die "$repo has no commit $new"
    # Taken first: a diff that fails is no "docs only"
    local files
    files="$(git -C "$dir" diff --no-renames --name-only "$old" "$new")" || die "$repo: no diff of ${old:0:7}..${new:0:7}"
    while read -r f; do
        if [ -n "$f" ] && is_code "$repo" "$f"; then say "$repo: code changed ($f)"; return 0; fi
    done <<< "$files"
    say "$repo: docs only between ${old:0:7} and ${new:0:7}"
    return 1
}

# The workspace's push builds when code changed: its own, or the engine's or a
# port's between the commits its pins named before and name now. Before is a
# push's last release, not its previous commit: GitHub keeps one pending run a
# group, cancelling the older, and a failed run releases nothing, so a later
# push of docs alone would leave their code unbuilt. A pull request's base.
pins_changed_code() {
    local before="${CI_BEFORE:-}" sha="$CI_SHA" f p old new
    if [ "$CI_EVENT" = workflow_dispatch ]; then
        say "run by hand -- building"
        return 0
    fi
    if [ "$CI_EVENT" = push ]; then
        before="$(last_release port-ex-machina '20')"
        [ -n "$before" ] || { say "no release yet -- building"; return 0; }
        say "against the last release, ${before:0:7}"
    fi
    if [ -z "$before" ] || [ "$before" = 0000000000000000000000000000000000000000 ] ||
       ! git -C "$DX_WORKSPACE" cat-file -e "$before^{commit}" 2>/dev/null; then
        say "cannot tell what changed -- building"
        return 0
    fi
    local files
    files="$(git -C "$DX_WORKSPACE" diff --no-renames --name-only "$before" "$sha")" ||
        die "port-ex-machina: no diff of ${before:0:7}..${sha:0:7}"
    while read -r f; do
        case "$f" in ''|ENGINE-PIN.txt|LAUNCHER-PIN.txt) continue ;; esac
        if is_code port-ex-machina "$f"; then say "port-ex-machina: code changed ($f)"; return 0; fi
    done <<< "$files"
    old="$(git -C "$DX_WORKSPACE" show "$before:ENGINE-PIN.txt" | engine_pin)"
    new="$(engine_pin < "$DX_WORKSPACE/ENGINE-PIN.txt")"
    if [ "$old" != "$new" ] && code_between DXEngine "$old" "$new"; then return 0; fi
    # A port's engine branch: newly pinned, or moved with code
    for p in $(engine_branch_ports < "$DX_WORKSPACE/ENGINE-PIN.txt"); do
        old="$(git -C "$DX_WORKSPACE" show "$before:ENGINE-PIN.txt" | engine_port_pin "$p")"
        new="$(engine_port_pin "$p" < "$DX_WORKSPACE/ENGINE-PIN.txt")"
        [ "$old" != "$new" ] || continue
        if [ -z "$old" ]; then say "$p: its engine branch newly pinned -- building"; return 0; fi
        if code_between DXEngine "$old" "$new"; then return 0; fi
    done
    for p in $(dx_ports); do
        old="$(git -C "$DX_WORKSPACE" show "$before:LAUNCHER-PIN.txt" | launcher_pin "$p")"
        new="$(launcher_pin "$p" < "$DX_WORKSPACE/LAUNCHER-PIN.txt")"
        [ "$old" != "$new" ] || continue
        if [ -z "$old" ]; then say "$p: newly pinned -- building"; return 0; fi
        if code_between dxlauncher "$old" "$new"; then return 0; fi
    done
    return 1
}

cmd_plan() {
    local repo="${CI_REPO##*/}" ports="${CI_PORTS:?}" base="${CI_BASE:-main}" engine p b list=() build=true release=false
    local pins="$DX_WORKSPACE/ENGINE-PIN.txt"
    CI_TMP="$(mktemp -d)"; trap 'rm -rf "$CI_TMP"' EXIT
    engine="$(engine_pin < "$pins")"
    case "$ports" in
        pins|all) mapfile -t list < <(dx_ports) ;;
        main)     ;;
        *)        list=("$ports") ;;
    esac
    # DXEngine's own run: into main (or by hand on it), main at its commit,
    # every port, a port's engine branch at its pin; into a port's branch,
    # the ports of that branch alone, the branch at its commit, main at its
    # pin.
    if [ "$repo" = DXEngine ]; then
        if [ "$base" = main ]; then
            engine="$CI_SHA"
        else
            local mine=()
            for p in "${list[@]}"; do
                [ "$(engine_port_branch "$p" < "$pins")" != "$base" ] || mine+=("$p")
            done
            [ ${#mine[@]} -gt 0 ] || say "no pinned port's engine is the branch $base: nothing to build"
            list=(${mine[@]+"${mine[@]}"})
        fi
    fi
    if [ "$ports" = pins ] && ! pins_changed_code; then
        build=false
        say "no code changed: nothing to build"
    fi
    if [ "$ports" = pins ] && [ "$build" = true ] && [ "$CI_REF" = refs/heads/main ] &&
       { [ "$CI_EVENT" = push ] || [ "$CI_EVENT" = workflow_dispatch ]; }; then
        release=true
        # A release says what changed for players in words of its own: the
        # pins' push whose RELEASE-NOTES.md is the last release's builds
        # nothing (notes_fresh)
        local prev
        prev="$(last_release port-ex-machina '20')"
        if ! notes_fresh "$prev" "$CI_SHA"; then
            [ "$CI_EVENT" != push ] ||
                die "RELEASE-NOTES.md is the last release's (${prev:0:7}): write what changed for players, commit it with the pins and push again"
            say "warning: RELEASE-NOTES.md is the last release's: this run's release has no words of its own"
        fi
    fi
    [ "$build" = true ] || list=()

    # Each port's launcher commit: the caller's own, or the pin; and a port
    # whose engine is a branch, the branch's commit and folder (DXEngine-<branch>,
    # checked out beside DXEngine/): DXEngine's own run's into that branch, or
    # the pin.
    local matrix="" launcher eng_port
    for p in ${list[@]+"${list[@]}"}; do
        launcher="$(launcher_pin "$p" < "$DX_WORKSPACE/LAUNCHER-PIN.txt")"
        [ "$repo" != dxlauncher ] || launcher="$CI_SHA"
        [ -n "$launcher" ] || die "$p is not pinned in LAUNCHER-PIN.txt"
        matrix+="${matrix:+,}{\"port\":\"$p\",\"launcher\":\"$launcher\""
        b="$(engine_port_branch "$p" < "$pins")"
        if [ -n "$b" ]; then
            eng_port="$(engine_port_pin "$p" < "$pins")"
            [ "$repo" != DXEngine ] || [ "$base" != "$b" ] || eng_port="$CI_SHA"
            matrix+=",\"engine\":\"$eng_port\",\"engine_dir\":\"DXEngine-$b\""
        fi
        matrix+="}"
    done
    printf 'workspace=%s\n' "$(git -C "$DX_WORKSPACE" rev-parse HEAD)"
    printf 'engine=%s\n' "$engine"
    printf 'ports=%s\n' "${#list[@]}"
    printf 'matrix={"include":[%s]}\n' "$matrix"
    printf 'recreation=%s\n' "$([ "$ports" = main ] && echo true || echo false)"
    printf 'main=%s\n' "$([ "$repo" = dxlauncher ] && echo "$CI_SHA" || echo main)"
    printf 'release=%s\n' "$release"
}

cmd_link() {
    local p="${1:?which port?}"
    [ -e "$DX_LAUNCHER/$p/.git" ] || die "no deusex-launcher/$p"
    dx_link_workspace "$DX_LAUNCHER/$p"
}

# The Windows port's tests run under Proton's wine (lib/common.sh): on CI the
# build this machine's Steam has, CachyOS's release, pinned.
PROTON_NAME=proton-cachyos-11.0-20261005-slr-x86_64
PROTON_URL=https://github.com/CachyOS/proton-cachyos/releases/download/cachyos-11.0-20261005-slr/$PROTON_NAME.tar.xz
PROTON_SHA256=096bfe73b506d6565b04ecc45214197a4091818f16ed91f5324b4d2082d0a263

cmd_proton() {
    local dir="$HOME/.local/share/Steam/compatibilitytools.d/$PROTON_NAME" tar
    if [ ! -x "$dir/files/bin/wine" ]; then
        tar="$(dx_fetch_cached "$PROTON_NAME.tar.xz" "$PROTON_URL" "$PROTON_SHA256")"
        dx_unpack_into "$tar" "$dir" files/bin/wine
    fi
    say "Proton ready: $dir"
    printf '%s\n' "$PROTON_NAME"
}

# Third-party code is not ours to fix: the engine's Thirdparty/ and what its
# DXGPU carries (glslang, VMA, volk, Vulkan's headers), the launcher's
# dependencies, built in its *-prefix/, and a console's toolchain and
# libraries' headers (deps/toolchains, deps/prefix, deps/src).
cmd_warnings() {
    local log="${1:?which log?}" hits
    [ -f "$log" ] || die "no log $log"
    hits="$(grep -E ': warning:' "$log" |
        grep -vE '/Thirdparty/|/DXGPU/src/(glslang|vk_mem_alloc|volk)/|/DXGPU/include/(vulkan|vk_video)/|-prefix/(src|tmp)/|/deps/(toolchains|prefix|src)/' |
        sort -u || true)"
    if [ -n "$hits" ]; then
        printf '%s\n' "$hits" | sed 's/^/::error::/'
        die "$(printf '%s\n' "$hits" | wc -l) warning(s) in our own code"
    fi
    say "no warnings in our own code"
}

# ctest passes a test that skips (exit 77): only the ones named may.
cmd_skips() {
    local log="${1:?which log?}" t name bad=0; shift
    [ -f "$log" ] || die "no log $log"
    while read -r name; do
        for t in "$@"; do [ "$t" != "$name" ] || continue 2; done
        echo "::error::$name was skipped"
        bad=1
    done < <(sed -n 's/.*Test *#[0-9]*: \([^ ]*\) .*\*\*\*Skipped.*/\1/p' "$log" | sort -u)
    [ "$bad" = 0 ] || die "tests were skipped that must run"
    say "no test skipped but: ${*:-none}"
}

# Each failed test named on the run's page without its log opened: ctest's
# line for it, an error annotation.
cmd_failed() {
    local log="${1:?which log?}"
    [ -f "$log" ] || die "no log $log"
    grep -E 'Test +#[0-9]+: .*\*\*\*(Failed|Timeout|Exception)' "$log" | sed 's/^ */::error::/' || true
}

# A port's files for the releases, from its staged app, beside it in
# build/<port>/: DX-<port>, the app as it ships, launcher and engine;
# DXEngine-<port>, the engine alone, its files as staging copies them
# (PORT_ENGINE_FILES), its notices, OpenAL Soft's where the port ships it
# and on Windows its runtime's, and on the Xbox 360 the DXEngine.args its
# title takes its words from; DXLauncher-<port>, the app but the engine. A
# zip for the Windows port and the Xbox 360 (whose app folder is DeusEx, as
# the console's Apps\DeusEx is), else a tarball; DXLauncher's folder,
# DXEngine's, or DeusEx.
cmd_package() {
    local p="${1:?which port?}" b="$DX_ROOT/build/${1:-}" tmp f files ext dir
    [ -d "$b/app" ] || die "nothing staged -- scripts/dx.sh stage $p"
    # Android's app is one APK, the engine and the launcher in it: its file
    # alone, checked as Android installs it (apk_check)
    if [ "$p" = android ]; then
        [ -f "$b/app/DeusEx.apk" ] || die "the staged app lacks DeusEx.apk -- scripts/dx.sh stage android"
        apk_check "$b/app/DeusEx.apk"
        cp "$b/app/DeusEx.apk" "$b/DX-android.apk"
        printf '%s\n' "$b/DX-android.apk"
        return 0
    fi
    # PortMaster's package: one zip as PortMaster's own are, Deus Ex.sh and
    # deusex/ at its top, laid out and checked by the port (port.sh's
    # port_package); no engine or launcher alone. Its shell keeps port.sh's
    # names out of this one; its status is not tested, so that set -e holds
    # in it as here (under || it would not) and a failed step ends the run.
    if [ "$p" = portmaster ]; then
        (
            # shellcheck disable=SC2034  # port.sh's port_package reads them
            SRC="$DX_LAUNCHER/$p" PORT_DIR="$DX_LAUNCHER/$p/ports/$p" BUILD="$b" APP="$b/app"
            # shellcheck source=/dev/null
            . "$PORT_DIR/port.sh"
            port_package
        )
        return 0
    fi
    # shellcheck source=/dev/null
    files="$(PORT_ENGINE_FILES="DXEngine DXEngine.pk3"; . "$DX_LAUNCHER/$p/ports/$p/port.sh"; echo "$PORT_ENGINE_FILES")"
    for f in $files DXEngine-LICENSE.md; do
        [ -f "$b/app/$f" ] || die "the staged app lacks $f -- scripts/dx.sh build $p, then stage"
    done
    case "$p" in windows-x86_64|xbox360) ext=zip ;; *) ext=tar.gz ;; esac
    case "$p" in xbox360) dir=DeusEx ;; *) dir=DXLauncher ;; esac
    tmp="$(mktemp -d "$b/.package.XXXXXX")"
    mkdir -p "$tmp/app" "$tmp/engine/DXEngine" "$tmp/launcher"
    cp -a "$b/app" "$tmp/app/$dir"
    cp -a "$b/app" "$tmp/launcher/$dir"
    for f in $files DXEngine-LICENSE.md; do
        cp -a "$b/app/$f" "$tmp/engine/DXEngine/"
        rm -f "$tmp/launcher/$dir/$f"
    done
    if [ -d "$b/app/licenses" ]; then
        cp -a "$b/app/licenses" "$tmp/engine/DXEngine/"
        rm -f "$tmp/launcher/$dir/licenses/OpenAL-Soft-COPYING.txt"
        # No folder left for it alone, where a port stages no other notice.
        rmdir "$tmp/launcher/$dir/licenses" 2>/dev/null || true
    fi
    # The console's engine title takes its words from the file beside it
    if [ "$p" = xbox360 ]; then
        [ -f "$b/app/DXEngine.args" ] || die "the staged app lacks DXEngine.args -- scripts/dx.sh stage $p"
        cp -a "$b/app/DXEngine.args" "$tmp/engine/DXEngine/"
    fi
    archive "$tmp/app" "$dir" "$b/DX-$p.$ext"
    archive "$tmp/engine" DXEngine "$b/DXEngine-$p.$ext"
    archive "$tmp/launcher" "$dir" "$b/DXLauncher-$p.$ext"
    rm -rf "$tmp"
    printf '%s\n' "$b/DX-$p.$ext" "$b/DXEngine-$p.$ext" "$b/DXLauncher-$p.$ext"
}

# An APK as Android takes it: signed, aligned for pages of 16 KiB, its four
# libraries (the engine's, the launcher's, dxl-cli's, SDL3's) and the C++
# runtime for arm64-v8a, its manifest naming the launcher's activity and the
# engine's in :game; said by the SDK's tools the build fetched.
apk_check() {   # <apk>
    local apk="$1" sdk="$DX_ROOT/deps/toolchains/android-sdk" bt lib aapt2
    bt="$(ls -d "$sdk"/build-tools/* 2>/dev/null | sort -V | tail -1)"
    [ -d "$bt" ] || die "no Android build-tools in $sdk -- scripts/dx.sh deps android"
    export JAVA_HOME="${JAVA_HOME:-$(ls -d "$DX_ROOT"/deps/toolchains/jdk-* | sort -V | tail -1)}"
    PATH="$JAVA_HOME/bin:$PATH" "$bt/apksigner" verify --print-certs "$apk" | head -n 3 >&2 ||
        die "$apk: not signed as Android installs it"
    "$bt/zipalign" -c -P 16 4 "$apk" || die "$apk: not aligned for pages of 16 KiB"
    for lib in libmain.so libdxlauncher.so libdxlcli.so libSDL3.so libc++_shared.so; do
        unzip -l "$apk" "lib/arm64-v8a/$lib" >/dev/null 2>&1 || die "$apk: no lib/arm64-v8a/$lib"
    done
    aapt2="$bt/aapt2"
    "$aapt2" dump xmltree --file AndroidManifest.xml "$apk" > "$apk.manifest.txt" || die "$apk: no manifest"
    grep -q 'io.github.juggymcnutty.dx.DXLauncherActivity' "$apk.manifest.txt" || die "$apk: no DXLauncherActivity"
    grep -q '":game"' "$apk.manifest.txt" || die "$apk: the engine's activity not in :game"
    rm -f "$apk.manifest.txt"
    say "$apk: signed, aligned, its libraries and activities there"
}

# A tarball's files belong to root, never to the runner's own user: root's tar
# restores the owner it records (bugs.md X.17).
archive() {   # <parent folder> <its folder to pack> <file>
    rm -f "$3"
    case "$3" in
        *.zip) (cd "$1" && cmake -E tar cf "$3" --format=zip "$2") ;;
        *)     tar -C "$1" --owner=0 --group=0 --numeric-owner -czf "$3" "$2" ;;
    esac
}

# The releases (docs/DEVELOPMENT.md#ci), of a run's files in <dir>: this
# repository's, every build of the run -- each port's app (DX-*), its engine
# alone (DXEngine-*) and its launcher alone (DXLauncher-*) -- tagged
# <date>-<sha8>; DXEngine's, the engine alone (DXEngine-*) of every port
# whose engine is main's, tagged <date>-<sha8> on main's commit, when its
# code changed since its last release or its build did since this
# repository's last (engine_build_changed), a rebuild of one commit the same
# day <date>-<sha8>.2 and on (free_tag); DXEngine's again, one per port whose
# engine is a branch of its own (ENGINE-PIN.txt's port lines), its engine
# alone (DXEngine-<port>.*), tagged <port>-<date>-<sha8> on the branch's
# commit, when its code or its build changed so; and dxlauncher's, one
# per port, its launcher alone (DXLauncher-<port>.*), tagged
# <port>-<date>-<sha8> on its branch's commit, when that branch's code
# changed since its last. The two others need RELEASES_TOKEN, a token that
# may write to them; GH_TOKEN is this repository's own. Each is tried, a
# failure failing the whole at the end.
cmd_publish() {
    local dist="${1:?which folder?}" ws="$DX_WORKSPACE" sha date eng p b c pin last prevws tag f rc=0
    [ -d "$dist" ] || die "no folder $dist"
    CI_TMP="$(mktemp -d)"; trap 'rm -rf "$CI_TMP"' EXIT
    sha="$(git -C "$ws" rev-parse HEAD)"
    date="$(date -u +%Y.%m.%d)"
    eng="$(engine_pin < "$ws/ENGINE-PIN.txt")"
    prevws="$(last_release port-ex-machina '20')"   # before this run's own
    RELEASE_TAG="$date-${sha:0:8}"
    local branched=() mains=() files=() all=()
    mapfile -t branched < <(engine_branch_ports < "$ws/ENGINE-PIN.txt")
    for p in $(dx_ports); do
        for b in ${branched[@]+"${branched[@]}"}; do [ "$b" != "$p" ] || continue 2; done
        # PortMaster's engine is in its package alone (cmd_package): none to
        # release alone, nor to judge main's engine release by
        [ "$p" != portmaster ] || continue
        mains+=("$p")
    done
    # This repository's release: each port's app alone, the engine and the
    # launcher alone being their own repositories'
    for f in "$dist"/DX-*; do [ ! -e "$f" ] || all+=("$f"); done
    notes_workspace "$sha" "$prevws" > "$CI_TMP/notes-ws.md"
    release "${GITHUB_REPOSITORY:-JuggyMcNutty/port-ex-machina}" "$RELEASE_TAG" "$sha" "$CI_TMP/notes-ws.md" \
        ${all[@]+"${all[@]}"} || rc=1
    if [ -z "${RELEASES_TOKEN:-}" ] && [ -z "${DX_CI_DRY:-}" ]; then
        echo "::warning::no RELEASES_TOKEN: neither DXEngine's release nor dxlauncher's published"
        return "$rc"
    fi
    # main's engine: the files of the ports that build it, not a branch's
    for p in ${mains[@]+"${mains[@]}"}; do
        for f in "$dist"/DXEngine-"$p".*; do [ ! -e "$f" ] || files+=("$f"); done
    done
    last="$(last_release DXEngine '20')"
    if [ -z "$last" ] || code_between DXEngine "$last" "$eng" ||
       engine_build_changed "$prevws" "$sha" ${mains[@]+"${mains[@]}"}; then
        notes_engine "$last" "$eng" "$sha" > "$CI_TMP/notes-engine.md"
        tag="$(free_tag DXEngine "$date-${eng:0:8}")"
        release JuggyMcNutty/DXEngine "$tag" "$eng" "$CI_TMP/notes-engine.md" ${files[@]+"${files[@]}"} || rc=1
    fi
    # Each engine branch's: its port's engine alone, on the branch's commit;
    # none for Android, whose engine and launcher are one APK, the
    # workspace's release's (cmd_package)
    for p in ${branched[@]+"${branched[@]}"}; do
        [ "$p" != android ] || continue
        b="$(engine_port_branch "$p" < "$ws/ENGINE-PIN.txt")"
        c="$(engine_port_pin "$p" < "$ws/ENGINE-PIN.txt")"
        last="$(last_release DXEngine "$p-20")"
        if [ -z "$last" ] || code_between DXEngine "$last" "$c" || engine_build_changed "$prevws" "$sha" "$p"; then
            files=()
            for f in "$dist"/DXEngine-"$p".*; do [ ! -e "$f" ] || files+=("$f"); done
            notes_engine_branch "$p" "$b" "$last" "$c" "$sha" > "$CI_TMP/notes-engine-$p.md"
            tag="$(free_tag DXEngine "$p-$date-${c:0:8}")"
            RELEASE_NOT_LATEST=1 release JuggyMcNutty/DXEngine "$tag" "$c" "$CI_TMP/notes-engine-$p.md" \
                ${files[@]+"${files[@]}"} || rc=1
        fi
    done
    # Each launcher branch's: its port's launcher alone; none for Android's
    # APK or PortMaster's zip, each its port's one file, the workspace's
    # release's (cmd_package)
    for p in $(dx_ports); do
        case "$p" in android|portmaster) continue ;; esac
        pin="$(launcher_pin "$p" < "$ws/LAUNCHER-PIN.txt")"
        last="$(last_release dxlauncher "$p-20")"
        if [ -z "$last" ] || code_between dxlauncher "$last" "$pin"; then
            notes_launcher "$p" "$last" "$pin" "$sha" > "$CI_TMP/notes-$p.md"
            release JuggyMcNutty/dxlauncher "$p-$date-${pin:0:8}" "$pin" "$CI_TMP/notes-$p.md" \
                "$dist"/DXLauncher-"$p".* || rc=1
        fi
    done
    return "$rc"
}

# engine_build_changed <workspace commit> <workspace commit> [<port>...]:
# whether what the engine's binaries are built with, besides its code,
# changed between two of this repository's commits: its build scripts or CI,
# or a pinned port branch's engine.cmake, toolchain, port.sh or
# cmake/deps.lock (SDL3's version among them) -- of the ports named, every
# pinned one where none is; or a port named whose engine branch is newly
# pinned. The first empty or unknown: changed.
engine_build_changed() {
    local old="$1" new="$2" f p a b files dir="$CI_TMP/dxlauncher.git"; shift 2
    [ -n "$old" ] && git -C "$DX_WORKSPACE" cat-file -e "$old^{commit}" 2>/dev/null || return 0
    [ $# -gt 0 ] || set -- $(dx_ports)
    files="$(git -C "$DX_WORKSPACE" diff --no-renames --name-only "$old" "$new")" ||
        die "port-ex-machina: no diff of ${old:0:7}..${new:0:7}"
    while read -r f; do
        case "$f" in
            scripts/engine.sh|scripts/dx.sh|scripts/lib/*|.github/workflows/ports.yml)
                say "the engine's build: $f changed"; return 0 ;;
        esac
    done <<< "$files"
    for p in "$@"; do
        a="$(git -C "$DX_WORKSPACE" show "$old:ENGINE-PIN.txt" | engine_port_pin "$p")"
        b="$(git -C "$DX_WORKSPACE" show "$new:ENGINE-PIN.txt" | engine_port_pin "$p")"
        [ -z "$b" ] || [ -n "$a" ] || { say "the engine's build: $p's engine branch newly pinned"; return 0; }
        a="$(git -C "$DX_WORKSPACE" show "$old:LAUNCHER-PIN.txt" | launcher_pin "$p")"
        b="$(git -C "$DX_WORKSPACE" show "$new:LAUNCHER-PIN.txt" | launcher_pin "$p")"
        [ "$a" != "$b" ] || continue
        [ -n "$a" ] || { say "the engine's build: $p newly pinned"; return 0; }
        [ -d "$dir" ] || owner_git clone -q --bare --filter=blob:none "$OWNER_GIT/dxlauncher.git" "$dir"
        files="$(git -C "$dir" diff --no-renames --name-only "$a" "$b")" ||
            die "dxlauncher: no diff of ${a:0:7}..${b:0:7}"
        while read -r f; do
            case "$f" in
                "ports/$p/engine.cmake"|"ports/$p/"toolchain*.cmake|"ports/$p/port.sh"|cmake/deps.lock)
                    say "the engine's build: $p's $f changed"; return 0 ;;
            esac
        done <<< "$files"
    done
    return 1
}

# free_tag <repository> <tag>: the tag, or the first of <tag>.2, .3, ... the
# repository has not, for a rebuild of one commit the same day.
free_tag() {
    local tags t="$2" n=2
    tags="$(owner_git ls-remote --tags --refs "$OWNER_GIT/$1.git" | sed 's|.*refs/tags/||')"
    while grep -qxF "$t" <<< "$tags"; do t="$2.$n"; n=$((n + 1)); done
    printf '%s\n' "$t"
}

# last_release <repository> <tag's start>: the commit of its newest release
# so tagged, or nothing. The tags start with their date, and of the latest
# day's the newest is the one whose commit is the latest (a day's sha8s sort
# anyhow: a day of three releases took its second, made the third's tag
# again and failed), read in the bare clone code_between keeps.
last_release() {
    local dir="$CI_TMP/$1.git" tag sha day latest="" best="" bestwhen=0 when
    [ -d "$dir" ] || owner_git clone -q --bare --filter=blob:none "$OWNER_GIT/$1.git" "$dir"
    while read -r tag sha; do
        day="${tag%-*}"
        if [[ "$day" > "$latest" ]]; then
            latest="$day"
            best=""
        fi
        [ "$day" = "$latest" ] || continue
        when="$(git -C "$dir" log -1 --format=%ct "$sha" 2>/dev/null || echo 0)"
        if [ -z "$best" ] || [ "$when" -gt "$bestwhen" ]; then
            best="$sha"
            bestwhen="$when"
        fi
    done < <(owner_git ls-remote --tags --refs "$OWNER_GIT/$1.git" |
             awk -v t="refs/tags/$2" 'index($2, t) == 1 { print $2, $1 }' | sort)
    printf '%s\n' "$best"
}

# release <owner/repository> <tag> <commit> <notes file> <file>...
release() {
    local repo="$1" tag="$2" target="$3" notes="$4" token; shift 4
    [ -e "${1:-}" ] || { echo "::error::$repo: no files to publish"; return 1; }
    if [ -n "${DX_CI_DRY:-}" ]; then
        say "would publish $repo $tag at ${target:0:8}: ${*##*/}"
        sed 's/^/    | /' "$notes" >&2
        return 0
    fi
    token="${RELEASES_TOKEN:-}"
    [ "${repo##*/}" != port-ex-machina ] || token="${GH_TOKEN:-}"
    # RELEASE_NOT_LATEST: a release beside the repository's own, which keeps
    # its "Latest" (a port's engine branch's, in DXEngine)
    local latest=()
    [ -z "${RELEASE_NOT_LATEST:-}" ] || latest=(--latest=false)
    if ! GH_TOKEN="$token" gh release create "$tag" "$@" --repo "$repo" --target "$target" \
            --title "$tag" --notes-file "$notes" ${latest[@]+"${latest[@]}"} 2> "$CI_TMP/gh.err"; then
        echo "::error::$repo $tag: $(tr '\n' ' ' < "$CI_TMP/gh.err")"
        return 1
    fi
    echo "::notice::$repo $tag: ${*##*/}"
}

# notes_fresh <the last release's commit or nothing> <commit>: whether
# RELEASE-NOTES.md changed since that release, so that a release's own words
# open its notes (the owner's, 2026-12-20: every release has them); true
# where there is no release to compare with.
notes_fresh() {
    local prev="$1" sha="$2"
    [ -n "$prev" ] && git -C "$DX_WORKSPACE" cat-file -e "$prev^{commit}" 2>/dev/null || return 0
    ! git -C "$DX_WORKSPACE" diff --quiet "$prev" "$sha" -- RELEASE-NOTES.md
}

# notes: before the pins' push (scripts/dx.sh check), whether the release it
# would publish has its own words: the pins as committed, against the last
# release, and RELEASE-NOTES.md since it. Needs the network; says so and
# passes without it.
cmd_notes() {
    local prev
    CI_TMP="$(mktemp -d)"; trap 'rm -rf "$CI_TMP"' EXIT
    CI_EVENT=push
    CI_SHA="$(git -C "$DX_WORKSPACE" rev-parse HEAD)"
    if ! prev="$(last_release port-ex-machina '20' 2>/dev/null)" || [ -z "$prev" ]; then
        echo "SKIP the last release cannot be read (no network?)"
        return 0
    fi
    if ! pins_changed_code >/dev/null 2>&1; then
        echo "OK   no code since the last release (${prev:0:7}): no release, no notes due"
    elif notes_fresh "$prev" "$CI_SHA"; then
        echo "OK   RELEASE-NOTES.md changed since the last release (${prev:0:7})"
    else
        echo "FAIL RELEASE-NOTES.md is the last release's (${prev:0:7}), and the pins' push would publish code: write what changed for players" >&2
        return 1
    fi
}

# The notes. Each names what it is built from, links what changed since the
# release before it, and says where the others are.
# This repository's notes: RELEASE-NOTES.md, the owner's words for players,
# where it changed since the last release (one that did not is the last
# release's, said again by no other); then where each port is installed
# from, and the engine's and launchers' changes as links to theirs.
notes_workspace() {   # <commit> <the last release's commit or nothing>
    local ws="$DX_WORKSPACE" sha="$1" prev="$2" p old new eng line
    if [ -f "$ws/RELEASE-NOTES.md" ] &&
       { [ -z "$prev" ] || ! git -C "$ws" cat-file -e "$prev^{commit}" 2>/dev/null ||
         ! git -C "$ws" diff --quiet "$prev" "$sha" -- RELEASE-NOTES.md; }; then
        cat "$ws/RELEASE-NOTES.md"
        printf '\n'
    else
        printf 'Builds of the latest engine and launchers.\n\n'
    fi
    game_files
    printf '| Platform | Download | Installing |\n|---|---|---|\n'
    for p in $(dx_ports); do
        line="$(port_row "$p")" || continue
        printf '%s\n' "$line"
    done
    printf '\n'
    # What changed in the engine and the launchers since the last release:
    # a link to each comparison, those that moved alone
    local rows=()
    eng="$(engine_pin < "$ws/ENGINE-PIN.txt")"
    old="$(pin_at "$prev" ENGINE-PIN.txt | engine_pin)"
    [ "$old" = "$eng" ] || rows+=("DXEngine: $(compare DXEngine "$old" "$eng")")
    for p in $(engine_branch_ports < "$ws/ENGINE-PIN.txt"); do
        new="$(engine_port_pin "$p" < "$ws/ENGINE-PIN.txt")"
        old="$(pin_at "$prev" ENGINE-PIN.txt | engine_port_pin "$p")"
        [ "$old" = "$new" ] || rows+=("DXEngine for $p: $(compare DXEngine "$old" "$new")")
    done
    for p in $(dx_ports); do
        new="$(launcher_pin "$p" < "$ws/LAUNCHER-PIN.txt")"
        old="$(pin_at "$prev" LAUNCHER-PIN.txt | launcher_pin "$p")"
        [ "$old" = "$new" ] || rows+=("DXLauncher for $p: $(compare dxlauncher "$old" "$new")")
    done
    if [ "${#rows[@]}" -gt 0 ]; then
        printf '**Changes**, commit by commit:\n\n'
        printf -- '- %s\n' "${rows[@]}"
    fi
}

# A pin file as the commit had it; nothing for no commit.
pin_at() {   # <commit or nothing> <file>
    [ -z "$1" ] || git -C "$DX_WORKSPACE" show "$1:$2" 2>/dev/null || true
}

# A port's row of the downloads: its platform, its file, its README's
# install steps
port_row() {   # <port>
    local p="$1" what ext
    case "$p" in
        linux-x86_64)    what="Linux, x86_64 (glibc 2.28 or newer)" ;;
        linux-aarch64)   what="Linux, aarch64 (glibc 2.28 or newer)" ;;
        windows-x86_64)  what="Windows 10 (1903) or newer, x86_64" ;;
        xbox360)         what="Xbox 360 (RGH or JTAG)" ;;
        android)         what="Android 11 or newer, arm64 (a pad, or touch)" ;;
        portmaster)      what="PortMaster's aarch64 handhelds (two sticks, one or none)" ;;
        *)               what="$p" ;;
    esac
    case "$p" in windows-x86_64|xbox360|portmaster) ext=zip ;; android) ext=apk ;; *) ext=tar.gz ;; esac
    printf '| %s | [`DX-%s.%s`](%s/port-ex-machina/releases/download/%s/DX-%s.%s) | [steps](%s/dxlauncher/blob/%s/README.md#download) |' \
        "$what" "$p" "$ext" "$OWNER_URL" "$RELEASE_TAG" "$p" "$ext" "$OWNER_URL" "$p"
}

notes_engine() {   # <last released commit or nothing> <commit> <workspace commit>
    printf 'DXEngine alone, at [`%s`](%s/DXEngine/commit/%s), for every port whose engine is main'\''s, each built as its launcher branch configures it at the commits [Port Ex Machina](%s/port-ex-machina) pins ([`%s`](%s/port-ex-machina/commit/%s)). With the launcher, each port'\''s app is in [Port Ex Machina'\''s releases](%s/port-ex-machina/releases).\n\n' \
        "${2:0:8}" "$OWNER_URL" "$2" "$OWNER_URL" "${3:0:8}" "$OWNER_URL" "$3" "$OWNER_URL"
    game_files
    changes DXEngine "$1" "$2"
}

notes_engine_branch() {   # <port> <branch> <last released commit or nothing> <commit> <workspace commit>
    printf 'DXEngine for %s alone, at [`%s`](%s/DXEngine/commit/%s), the head of branch [`%s`](%s/DXEngine/tree/%s) that [Port Ex Machina](%s/port-ex-machina) pins ([`%s`](%s/port-ex-machina/commit/%s)), built as its launcher branch configures it. With the launcher, the app is in [Port Ex Machina'\''s releases](%s/port-ex-machina/releases).\n\n' \
        "$1" "${4:0:8}" "$OWNER_URL" "$4" "$2" "$OWNER_URL" "$2" "$OWNER_URL" "${5:0:8}" "$OWNER_URL" "$5" "$OWNER_URL"
    game_files
    changes DXEngine "$3" "$4"
}

notes_launcher() {   # <port> <last released commit or nothing> <commit> <workspace commit>
    printf 'DXLauncher for %s alone, at [`%s`](%s/dxlauncher/commit/%s), the head of branch [`%s`](%s/dxlauncher/tree/%s) that [Port Ex Machina](%s/port-ex-machina) pins ([`%s`](%s/port-ex-machina/commit/%s)). The engine is in [DXEngine'\''s releases](%s/DXEngine/releases); both together, in [Port Ex Machina'\''s](%s/port-ex-machina/releases).\n\n' \
        "$1" "${3:0:8}" "$OWNER_URL" "$3" "$1" "$OWNER_URL" "$1" "$OWNER_URL" "${4:0:8}" "$OWNER_URL" "$4" "$OWNER_URL" "$OWNER_URL"
    game_files
    changes dxlauncher "$2" "$3"
}

game_files() {
    printf '**You supply your own game files. None are included.** What each port is and how far along: [the ports](%s/port-ex-machina#engine-ports).\n\n' "$OWNER_URL"
}

# What changed in a repository between two commits: the comparison, and its
# commits' subjects, cut short (each says it all at the link), fifty at most.
changes() {   # <repository> <old or nothing> <new>
    local repo="$1" old="$2" new="$3" dir="$CI_TMP/$1.git" n
    printf '### What changed\n\n'
    if [ -z "$old" ]; then
        printf 'The first release.\n'
        return 0
    fi
    [ -d "$dir" ] || owner_git clone -q --bare --filter=blob:none "$OWNER_GIT/$repo.git" "$dir"
    printf '%s\n\n' "$(compare "$repo" "$old" "$new")"
    n="$(git -C "$dir" rev-list --no-merges --count "$old..$new")"
    git -C "$dir" log --no-merges --reverse -n 50 --format='%h%x09%H%x09%s' "$old..$new" |
        awk -F '\t' -v url="$OWNER_URL/$repo/commit/" '{
            s = $3; if (length(s) > 200) s = substr(s, 1, 200) "..."
            printf "- %s ([`%s`](%s%s))\n", s, $1, url, $2 }'
    [ "$n" -le 50 ] || printf '\nAnd %s more: the comparison has them all.\n' "$((n - 50))"
}

compare() {   # <repository> <old> <new>
    if [ -z "$2" ]; then echo "--"
    elif [ "$2" = "$3" ]; then echo "unchanged"
    else printf '[%s...%s](%s/%s/compare/%s...%s)\n' "${2:0:7}" "${3:0:7}" "$OWNER_URL" "$1" "$2" "$3"
    fi
}

cmd="${1:-}"; [ -n "$cmd" ] || usage; shift
case "$cmd" in
    plan)     cmd_plan ;;
    link)     cmd_link "$@" ;;
    proton)   cmd_proton ;;
    warnings) cmd_warnings "$@" ;;
    skips)    cmd_skips "$@" ;;
    failed)   cmd_failed "$@" ;;
    package)  cmd_package "$@" ;;
    publish)  cmd_publish "$@" ;;
    notes)    cmd_notes ;;
    -h|--help|help) usage ;;
    *)        die "unknown command '$cmd' (scripts/ci.sh help)" ;;
esac
