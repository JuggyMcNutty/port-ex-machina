#!/usr/bin/env bash
# The one entry point: fetch, build, stage and ship a port.
#
#   scripts/dx.sh fetch                       the engine, the launcher's branches and the RE (if absent)
#   scripts/dx.sh ports                       list the ports
#   scripts/dx.sh deps    <port>              toolchains and sysroot into deps/
#   scripts/dx.sh build   <port> [launcher|engine]   default: both, if the port ships the engine
#   scripts/dx.sh stage   <port>              build/<port>/app: exactly what ships
#   scripts/dx.sh deploy  <port> [args]       build, stage, send the app to the device (port-specific)
#   scripts/dx.sh run     <port> [args]       run the staged app here (native ports; Windows' under Wine)
#   scripts/dx.sh profile <port> [args]       frame-time profile on the device (port-specific)
#   scripts/dx.sh test    [<port>]            a port's host build + unit tests (default: linux-x86_64),
#                                             then its own (port_test: Windows' under Wine)
#   scripts/dx.sh check                       every repository's docs, the pins, port files, ABI, game builds
#
# A port is a branch of the launcher, checked out beside this repository in
# deusex-launcher/<port> (scripts/launcher.sh); what it provides is in
# docs/PORTING.md.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
export DX_WORKSPACE   # PortMaster's fetch-sysroot.sh loads lib/common.sh from it

RE_URL="https://github.com/JuggyMcNutty/dx-reverse-info.git"

usage() { sed -n '2,18p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 2; }

load_port() {
    PORT="${1:-}"
    [ -n "$PORT" ] || die "which port? ($(dx_ports | tr '\n' ' '))"
    SRC="$DX_LAUNCHER/$PORT"
    # A port is pinned once its branch is pushed (scripts/launcher.sh pin);
    # before that, its worktree alone makes it one, with a warning. (A here
    # string, not a pipe: grep -q stops reading at its match, and under
    # pipefail the writer's SIGPIPE would fail the test.)
    if ! grep -qx -- "$PORT" <<< "$(dx_ports)"; then
        [ -e "$SRC/.git" ] || die "no port '$PORT' (have: $(dx_ports | tr '\n' ' '))"
        say "warning: $PORT is not pinned in LAUNCHER-PIN.txt -- its worktree's branch, unpushed"
    fi
    [ -e "$SRC/.git" ] || die "no deusex-launcher/$PORT -- scripts/launcher.sh fetch"
    PORT_DIR="$SRC/ports/$PORT"
    [ -f "$PORT_DIR/port.sh" ] || die "deusex-launcher/$PORT has no ports/$PORT/port.sh"
    BUILD="$DX_ROOT/build/$PORT"
    LAUNCHER_BUILD="$SRC/build/$PORT/launcher"   # the port's preset builds in its checkout
    APP="$BUILD/app"

    # Defaults a port.sh may override.
    PORT_DESC=""
    PORT_ENGINE=0
    PORT_LAUNCHER=deusex-launcher   # the launcher's program, which run starts; none while a port has
                                    # the engine alone (its first months), and stage takes the engine's
    PORT_ENGINE_FILES="DXEngine DXEngine.pk3"   # the engine's build that stage copies, its program first
    port_deps()   { say "$PORT: nothing to fetch"; }
    port_stage()  { :; }
    port_deploy() { die "$PORT has no deploy step; its app is $APP"; }
    port_run()    { die "$PORT does not run on this machine; deploy it instead"; }
    port_profile() { die "$PORT has no profile step"; }
    port_test()   { :; }
    # shellcheck source=/dev/null
    . "$PORT_DIR/port.sh"
}

has_preset() {
    grep -q "\"name\": \"$1\"" "$SRC/CMakePresets.json"
}

cmd_build() {
    local what="${1:-all}"
    case "$what" in
        all|launcher)
            if [ -z "$PORT_LAUNCHER" ]; then
                [ "$what" = all ] || die "$PORT has no launcher program yet -- see its ports/$PORT/README.md"
                say "$PORT has no launcher program yet: the engine alone"
            else
                has_preset "$PORT" || die "$PORT has no build preset -- see its ports/$PORT/README.md"
                (cd "$SRC" && cmake --preset "$PORT" && cmake --build --preset "$PORT" -j"$(nproc)")
            fi
            ;;
    esac
    case "$what" in
        all|engine)
            if [ "$PORT_ENGINE" = 1 ]; then
                "$DX_WORKSPACE/scripts/engine.sh" build "$PORT"
            elif [ "$what" = engine ]; then
                die "$PORT does not build the engine -- see its ports/$PORT/README.md"
            fi
            ;;
        launcher) ;;
        *) die "build what? launcher, engine or nothing for both" ;;
    esac
}

# The app directory is laid out exactly as it ships, from empty: the
# binaries and what the launcher's install rules add, the port's own
# packaging/ over them (a device's app files: its entry script, icon and
# hooks), and the engine's files (PORT_ENGINE_FILES: DXEngine with its
# DXEngine.pk3, unless the port names others). A port with no launcher
# program yet stages its packaging/ and the engine alone.
cmd_stage() {
    if [ -n "$PORT_LAUNCHER" ]; then
        [ -x "$LAUNCHER_BUILD/$PORT_LAUNCHER" ] || die "no launcher build -- scripts/dx.sh build $PORT"
    else
        [ -f "$BUILD/engine/${PORT_ENGINE_FILES%% *}" ] || die "no engine build -- scripts/dx.sh build $PORT"
    fi
    rm -rf "$APP"
    mkdir -p "$APP"
    [ -z "$PORT_LAUNCHER" ] || cmake --install "$LAUNCHER_BUILD" --prefix "$APP" >/dev/null
    [ ! -d "$PORT_DIR/packaging" ] || cp -a "$PORT_DIR/packaging/." "$APP/"
    local sh
    for sh in "$APP"/*.sh; do
        [ ! -f "$sh" ] || chmod +x "$sh"
    done

    if [ "$PORT_ENGINE" = 1 ]; then
        local e="$BUILD/engine" f
        if [ -f "$e/${PORT_ENGINE_FILES%% *}" ]; then
            for f in $PORT_ENGINE_FILES; do
                [ -f "$e/$f" ] || die "the engine build in $e lacks $f -- scripts/dx.sh build $PORT"
                cp "$e/$f" "$APP/"
            done
            # Its notices, and those of the code it carries, with it.
            cp "$(dx_engine_dir "$PORT")/LICENSE.md" "$APP/DXEngine-LICENSE.md"
        else
            say "warning: no engine build in $e -- staged the launcher only (scripts/dx.sh build $PORT engine)"
        fi
    fi

    port_stage
    say "staged $APP"
}

# Every port branch builds for the host (the linux-x86_64 preset): its tests,
# a device profile's among them, run there. Then the port's own, where it has
# them (port_test): the Windows port's, cross-built, under Wine.
cmd_test() {
    local p="${1:-linux-x86_64}"
    local src="$DX_LAUNCHER/$p"
    [ -e "$src/.git" ] || die "no deusex-launcher/$p -- scripts/launcher.sh fetch"
    cd "$src"
    cmake --preset linux-x86_64 >/dev/null
    cmake --build --preset linux-x86_64 -j"$(nproc)"
    # A test that skips passes ctest: here, the development machine, with its
    # display and gamefiles/, every one must run, but those DX_TEST_SKIPS
    # names (CI names its own: ports.yml, ci.sh skips)
    local log="$DX_ROOT/build/$p/test.log"
    mkdir -p "${log%/*}"
    ctest --preset linux-x86_64 2>&1 | tee "$log" || die "tests failed -- $log"
    # shellcheck disable=SC2086
    "$DX_WORKSPACE/scripts/ci.sh" skips "$log" ${DX_TEST_SKIPS:-}
    [ ! -f "$src/ports/$p/port.sh" ] || ( load_port "$p"; port_test )
}

cmd_fetch() {
    "$DX_WORKSPACE/scripts/engine.sh" fetch
    "$DX_WORKSPACE/scripts/launcher.sh" fetch
    if [ -d "$DX_RE/.git" ]; then
        say "RE clone present: $DX_RE"
    else
        git clone "$RE_URL" "$DX_RE"
        dx_git_identity "$DX_RE"
    fi
}

# android_pages <app>: each library of the staged APK, SDL3's and the C++
# runtime's with ours, its load segments mappable on a device of 16 KiB
# pages (the NDK's llvm-readelf, the host's readelf where there is none).
android_pages() {
    local app="$1" f type off va al rc=0 readelf bad tmp
    readelf="$(ls "$DX_ROOT"/deps/toolchains/android-sdk/ndk/*/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-readelf 2>/dev/null | tail -n 1)"
    readelf="${readelf:-readelf}"
    [ -f "$app/DeusEx.apk" ] || { say "skipped android: no APK staged (scripts/dx.sh stage android)"; return 0; }
    tmp="$(mktemp -d)"
    unzip -q -o "$app/DeusEx.apk" 'lib/arm64-v8a/*.so' -d "$tmp" || { echo "FAIL $app/DeusEx.apk: no libraries" >&2; rm -rf "$tmp"; return 1; }
    for f in "$tmp"/lib/arm64-v8a/*.so; do
        bad="$("$readelf" -lW "$f" | while read -r type off va _ _ _ _ al; do
            [ "$type" = LOAD ] || continue
            al="${al##* }"
            if [ $((al)) -lt 16384 ] || [ $(((va - off) % 16384)) -ne 0 ]; then echo "$va"; fi
        done)"
        if [ -n "$bad" ]; then
            echo "FAIL DeusEx.apk's ${f##*/}: a load segment not aligned for pages of 16 KiB" >&2; rc=1
        else
            echo "OK   DeusEx.apk's ${f##*/}: pages of 16 KiB"
        fi
    done
    rm -rf "$tmp"
    return "$rc"
}

cmd_check() {
    local rc=0 p
    say "== docs"
    "$DX_WORKSPACE/scripts/check-docs.sh" || rc=1

    say "== engine pin"
    if [ -d "$DX_ENGINE/.git" ]; then
        "$DX_WORKSPACE/scripts/engine.sh" check || rc=1
    else
        say "skipped: no engine clone (scripts/engine.sh fetch)"
    fi

    say "== launcher pins"
    if [ -d "$DX_LAUNCHER/main/.git" ]; then
        "$DX_WORKSPACE/scripts/launcher.sh" check || rc=1
    else
        say "skipped: no launcher clone (scripts/launcher.sh fetch)"
    fi

    # The release the pins' push would publish has the owner's words of its
    # own (scripts/ci.sh notes; CI's plan refuses the push otherwise).
    say "== release notes"
    "$DX_WORKSPACE/scripts/ci.sh" notes || rc=1

    say "== ports"
    for p in $(dx_ports); do
        local dir="$DX_LAUNCHER/$p/ports/$p" f missing=""
        [ -d "$DX_LAUNCHER/$p" ] || continue
        for f in port.cmake port.sh README.md; do
            [ -f "$dir/$f" ] || missing="$missing $f"
        done
        # PORT_ENGINE=1 anywhere: a port may set it only when built natively.
        if grep -q 'PORT_ENGINE=1' "$dir/port.sh" 2>/dev/null && [ ! -f "$dir/engine.cmake" ]; then
            missing="$missing engine.cmake"
        fi
        if [ -n "$missing" ]; then echo "FAIL ports/$p lacks$missing" >&2; rc=1; else echo "OK   ports/$p"; fi
    done

    # A Linux port's glibc ceiling, or a Windows port's floor and the DLLs its
    # programs import (dx_abi_args): the branch's scripts/check-abi.sh.
    say "== ABI of staged builds"
    for p in $(dx_ports); do
        local src="$DX_LAUNCHER/$p" app="$DX_ROOT/build/$p/app" abi bins=() files
        [ -f "$src/ports/$p/port.cmake" ] || continue
        # An engine staged is staged whole (PORT_ENGINE_FILES).
        files="$(PORT_ENGINE_FILES="DXEngine DXEngine.pk3"; . "$src/ports/$p/port.sh"; echo "$PORT_ENGINE_FILES")"
        if [ -f "$app/${files%% *}" ]; then
            for f in $files; do
                [ -f "$app/$f" ] || { echo "FAIL build/$p/app lacks $f -- scripts/dx.sh build $p, then stage" >&2; rc=1; }
            done
        fi
        # A launcher staged has DXController's folder whole: the mod's
        # package, from its pinned release zip (scripts/dx.sh deps), its
        # licence and README, and the launcher's patch.
        if [ -d "$app/data" ]; then
            for f in DXController.u COPYING README; do
                [ -f "$app/data/dxcontroller/$f" ] ||
                    { echo "FAIL build/$p/app lacks data/dxcontroller/$f -- scripts/dx.sh deps $p, build, stage" >&2; rc=1; }
            done
            compgen -G "$app/data/dxcontroller/*.dxlpatch" >/dev/null ||
                { echo "FAIL build/$p/app lacks DXController's patch in data/dxcontroller" >&2; rc=1; }
            # Nothing else of the mod's release: never a DeusEx.u, nor its exe or DLL.
            for f in "$app"/data/dxcontroller/* "$app"/DeusEx.u "$app"/DeusEx.exe "$app"/SDL3.dll; do
                case "${f##*/}" in DXController.u|COPYING|README|*.dxlpatch|'*') continue ;; esac
                [ ! -e "$f" ] || { echo "FAIL build/$p/app holds ${f#"$app"/}: no file of the mod's but DXController.u ships" >&2; rc=1; }
            done
        fi
        # Android's: no glibc, its libraries' load segments aligned for
        # pages of 16 KiB, which newer devices use and older ones accept,
        # each one's address and file offset congruent at it.
        if grep -q '^set(DXL_OS android)' "$src/ports/$p/port.cmake"; then
            android_pages "$app" || rc=1
            continue
        fi
        abi="$(dx_abi_args "$src/ports/$p/port.cmake")"
        [ -n "$abi" ] || continue
        for f in deusex-launcher dxl-cli DXEngine "$app"/*.exe "$app"/*.dll "$app"/*.so.*; do
            f="$app/${f##*/}"
            [ -f "$f" ] && bins+=("$f")
        done
        [ ${#bins[@]} -gt 0 ] || { say "skipped $p: nothing staged (scripts/dx.sh stage $p)"; continue; }
        # shellcheck disable=SC2086
        "$src/scripts/check-abi.sh" $abi "${bins[@]}" || rc=1
    done

    # The builds of Deus Ex a launcher takes are its engine's: it plays a
    # DeusEx.exe whose SHA1 its own list has, or one of another beside the
    # packages of 1112fm, by the GUIDs its own list has (bugs.md D.89).
    say "== the launchers' game builds against the engine's"
    local engine_db want have want_pkg have_pkg
    if [ -f "$DX_ENGINE/DXEngine/UE1GameDatabase.h" ]; then
        for p in $(dx_ports); do
            local db="$DX_LAUNCHER/$p/src/core/gamedb.c"
            [ -f "$db" ] || continue
            engine_db="$(dx_engine_dir "$p")/DXEngine/UE1GameDatabase.h"
            [ -f "$engine_db" ] || { echo "FAIL $p: no ${engine_db#"$DX_ROOT"/} -- scripts/engine.sh fetch" >&2; rc=1; continue; }
            # A file with none of them is a FAIL below, not grep's exit under pipefail
            want="$(grep -oE '"[0-9a-f]{40}"' "$engine_db" | tr -d '"' | sort || true)"
            want_pkg="$(grep -oE '"[A-Za-z]+\.u", "[0-9A-Fa-f]{32}"' "$engine_db" | tr -d '" ' | sort || true)"
            have="$(grep -oE '"[0-9a-f]{40}"' "$db" | tr -d '"' | sort || true)"
            have_pkg="$(grep -oE '"[A-Za-z]+\.u", "[0-9A-Fa-f]{32}"' "$db" | tr -d '" ' | sort || true)"
            if [ "$have" = "$want" ] && [ -n "$want_pkg" ] && [ "$have_pkg" = "$want_pkg" ]; then
                echo "OK   $p: src/core/gamedb.c"
            else
                echo "FAIL $p: src/core/gamedb.c's builds or packages are not the engine's UE1GameDatabase.h's" >&2
                rc=1
            fi
        done
    else
        say "skipped: no engine clone (scripts/engine.sh fetch)"
    fi

    [ "$rc" = 0 ] && say "all checks passed" || say "checks FAILED"
    return "$rc"
}

cmd_ports() {
    local p
    for p in $(dx_ports); do
        if [ -e "$DX_LAUNCHER/$p/.git" ]; then
            ( load_port "$p"; printf '%-18s %s\n' "$p" "$PORT_DESC" )
        else
            printf '%-18s %s\n' "$p" "(not checked out -- scripts/launcher.sh fetch)"
        fi
    done
}

# A deploy is always of the current tree: build (incremental) and stage first,
# then the port's port_deploy. An engine with uncommitted changes -- the
# profiling hooks, most likely -- ships with a warning, not silently.
cmd_deploy() {
    cmd_build
    cmd_stage
    local eng; eng="$(dx_engine_dir "$PORT")"
    if [ "$PORT_ENGINE" = 1 ] && [ -e "$eng/.git" ] && ! git -C "$eng" diff --quiet HEAD -- . ':(exclude)docs' ':(exclude)tools'; then
        say "warning: the engine has uncommitted changes (profiling hooks? tools/perf/perf.sh off) -- deploying them"
    fi
    port_deploy "$@"
}

cmd="${1:-}"; [ -n "$cmd" ] || usage; shift
case "$cmd" in
    fetch)  cmd_fetch ;;
    ports)  cmd_ports ;;
    deps)   load_port "${1:-}"; shift || true; port_deps "$@" ;;
    build)  load_port "${1:-}"; shift || true; cmd_build "$@" ;;
    stage)  load_port "${1:-}"; cmd_stage ;;
    deploy) load_port "${1:-}"; shift || true; cmd_deploy "$@" ;;
    run)    load_port "${1:-}"; shift || true
            [ -f "$APP/${PORT_LAUNCHER:-${PORT_ENGINE_FILES%% *}}" ] || die "nothing staged -- scripts/dx.sh stage $PORT"
            port_run "$@" ;;
    profile) load_port "${1:-}"; shift || true; port_profile "$@" ;;
    test)   cmd_test "$@" ;;
    check)  cmd_check ;;
    -h|--help|help) usage ;;
    *)      die "unknown command '$cmd' (scripts/dx.sh help)" ;;
esac
