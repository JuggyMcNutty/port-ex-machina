# Shared by scripts/dx.sh, engine.sh, launcher.sh, recreation.sh, wine.sh,
# check-docs.sh and ci.sh; by the ports' port.sh files (on their launcher
# branches, sourced by dx.sh, engine.sh and ci.sh) and PortMaster's
# fetch-sysroot.sh; and by the engine's tools/host-tools.sh. Sourced, never run; expects bash with
# set -euo pipefail.

# The layout (docs/DEVELOPMENT.md#the-repositories): each repository in its
# own folder of one parent, DX_ROOT, beside what none of them owns.
DX_WORKSPACE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"   # this repository
DX_ROOT="$(dirname "$DX_WORKSPACE")"
DX_ENGINE="$DX_ROOT/DXEngine"
DX_LAUNCHER="$DX_ROOT/deusex-launcher"     # main/, and a worktree per port
DX_RE="$DX_ROOT/dx-reverse-info"
DX_DEPS="$DX_ROOT/deps"

say() { printf '%s\n' "$*" >&2; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# The ports are the ones LAUNCHER-PIN.txt pins: each a branch of the launcher.
dx_ports() {
    awk '$1 == "port" { print $2 }' "$DX_WORKSPACE/LAUNCHER-PIN.txt"
}

# dx_engine_worktree <dir> [<clone>]: whether <dir> is a worktree of the
# engine's clone (DXEngine, or <clone>): a folder named DXEngine-* that is
# another repository's, or a clone of its own, is no engine branch.
dx_engine_worktree() {
    local clone="${2:-$DX_ENGINE}" mine theirs
    [ -e "$1/.git" ] && [ -e "$clone/.git" ] || return 1
    mine="$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || return 1
    theirs="$(git -C "$clone" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || return 1
    [ "$mine" = "$theirs" ]
}

# dx_engine_dir <port>: the engine checkout a port builds. A port whose engine
# is a branch of its own (a port line of ENGINE-PIN.txt) builds its worktree,
# DXEngine-<branch>, beside the clone; before its pin, a worktree of the
# clone DXEngine-<port> alone makes it one, with a warning. Any other port
# builds the clone, DXEngine, on main.
dx_engine_dir() {
    local b
    b="$(awk -v p="$1" '$1 == "port" && $2 == p { print $3 }' "$DX_WORKSPACE/ENGINE-PIN.txt")"
    if [ -n "$b" ]; then
        printf '%s\n' "$DX_ROOT/DXEngine-$b"
    elif dx_engine_worktree "$DX_ROOT/DXEngine-$1"; then
        say "warning: the engine's branch $1 is not pinned in ENGINE-PIN.txt -- DXEngine-$1's branch, unpushed"
        printf '%s\n' "$DX_ROOT/DXEngine-$1"
    else
        printf '%s\n' "$DX_ENGINE"
    fi
}

# dx_link_workspace <launcher checkout>
#
# A port's toolchain files find deps/ beside its sources, test_gamefiles
# finds gamefiles/ there, and test_installer_gog GOG's installer of the game
# in reference/: each the one beside the repositories, two levels up. Each
# checkout's build/ is its own (a device's host build and the desktop's would
# otherwise share one).
dx_link_workspace() {
    ln -sfn ../../deps "$1/deps"
    ln -sfn ../../gamefiles "$1/gamefiles"
    ln -sfn ../../reference "$1/reference"
}

# dx_git_identity <fresh clone>
#
# A fresh clone commits as this repository's clone does: its own local
# user.name and user.email, where it has them (docs/DEVELOPMENT.md#commits),
# and otherwise git's, so a clone of anyone else's keeps their identity.
dx_git_identity() {
    local key value
    for key in user.name user.email; do
        value="$(git -C "$DX_WORKSPACE" config --local --get "$key" || true)"
        [ -z "$value" ] || git -C "$1" config "$key" "$value"
    done
}

# ---- devices over SSH -------------------------------------------------------
# A port sets DEVICE, DEVICE_USER, DEVICE_PASS (defaults in its port.sh, all
# overridable from the environment). sshpass -e reads the password from
# SSHPASS, so it never appears on a command line.
DX_SSHOPTS=(-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o ConnectTimeout=15)

dx_ssh() {
    command -v sshpass >/dev/null || die "sshpass is needed to reach the device"
    SSHPASS="$DEVICE_PASS" sshpass -e ssh "${DX_SSHOPTS[@]}" "$DEVICE_USER@$DEVICE" "$@"
}

# dx_ssh_sync <local dir> <device dir> [./path to leave alone]...
#
# Makes the device's copy of a staged app match it, and proves it did. Only
# files whose checksum differs are sent. The device's copies of those files are
# kept first in <device dir>/.prev-<device date-time>, so any deploy can be
# rolled back by copying one back. Afterwards every file is checksummed on the
# device against the staged one. Nothing on the device is deleted, and the
# paths to leave alone (the owner's own files) are never sent.
dx_ssh_sync() {
    local src="$1" dst="$2"; shift 2
    local f s files=() changed=()
    while IFS= read -r -d '' f; do
        for s in "$@"; do [ "$f" = "$s" ] && continue 2; done
        files+=("$f")
    done < <(cd "$src" && find . -type f -print0 | sort -z)
    [ ${#files[@]} -gt 0 ] || die "nothing to send in $src"
    local manifest; manifest="$(cd "$src" && md5sum "${files[@]}")"
    # tar takes the device's folder as a word of its command, which an SSH
    # without a shell splits at a blank (dx_ssh_script)
    [[ "$dst" =~ ^[A-Za-z0-9/._+-]+$ ]] || die "the device's folder has a character a command's word cannot carry: $dst"

    # busybox sh on the far side, each step a script on sh -s's input with
    # its own input inline. Not mapfile < <(...): that hides ssh's exit
    # status, and an unreachable device would read as one that already has
    # everything.
    local out
    out="$({ printf 'mkdir -p %s && cd %s || exit 1\n' "$(dx_sq "$dst")" "$(dx_sq "$dst")"
             cat <<'EOS'
while read -r sum f; do
    [ -f "$f" ] && [ "$(md5sum "$f" | cut -d" " -f1)" = "$sum" ] || echo "$f"
done <<'DX_EOF'
EOS
             printf '%s\nDX_EOF\n' "$manifest"; } | dx_ssh_script)" ||
        die "cannot reach $DEVICE_USER@$DEVICE (asleep?) -- nothing was sent"
    [ -z "$out" ] || mapfile -t changed <<< "$out"
    if [ ${#changed[@]} -eq 0 ]; then
        say "the device already has this build (${#files[@]} files)"
    else
        local prev
        prev="$({ printf 'cd %s || exit 1\n' "$(dx_sq "$dst")"
                  cat <<'EOS'
p=.prev-$(date +%Y%m%d-%H%M%S); n=0
while read -r f; do
    [ -f "$f" ] || continue
    mkdir -p "$p/$(dirname "$f")" && cp -p "$f" "$p/$f" && n=$((n + 1))
done <<'DX_EOF'
EOS
                  printf '%s\n' "${changed[@]}"
                  printf 'DX_EOF\nif [ "$n" -gt 0 ]; then echo "$p"; fi\n'; } | dx_ssh_script)"
        (cd "$src" && tar -cf - "${changed[@]}") | dx_ssh tar -C "$dst" -xf -
        say "sent ${#changed[@]} of ${#files[@]} files: ${changed[*]#./}"
        [ -z "$prev" ] || say "the device's previous copies: $dst/$prev"
    fi

    local sums
    sums="$({ printf 'cd %s || exit 1\n' "$(dx_sq "$dst")"
              printf 'xargs md5sum <<%s\n' "'DX_EOF'"
              printf '%s\n' "${files[@]}"
              printf 'DX_EOF\n'; } | dx_ssh_script)"
    if [ "$sums" != "$manifest" ]; then
        diff <(printf '%s\n' "$manifest") <(printf '%s\n' "$sums") >&2 || true
        die "the device's copy does not match $src"
    fi
    say "verified ${#files[@]} files on the device"
}

# dx_ssh_script: the POSIX sh script on stdin run on the device by sh -s, so
# that it runs where the SSH gives a command no shell as anywhere else:
# spruceOS 4.2.0's dropbear wrapper execs a command's words as they come, so
# a quote, a ;, a && or a $VAR in the command itself fails there.
dx_ssh_script() {
    dx_ssh 'sh -s'
}

# dx_sq <word>: the word single-quoted for a device's sh script.
dx_sq() {
    printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"
}

# ---- Bootlin toolchains -----------------------------------------------------
# dx_fetch_bootlin <name> <glibc-max>: the toolchain as Bootlin names it, and the device's glibc
#
# Into deps/toolchains/<name>. Refuses a toolchain whose own glibc is newer than
# the ceiling: glibc 2.34 re-versioned the startup symbols, so anything linked
# against a newer one emits __libc_start_main@GLIBC_2.34 from crt1.o and will
# not load on an older device, whatever our own code calls.
dx_fetch_bootlin() {
    local name="$1" max="$2"
    local arch="${name%%--*}"
    local dest="$DX_DEPS/toolchains"
    local url="https://toolchains.bootlin.com/downloads/releases/toolchains/$arch/tarballs/$name.tar.bz2"
    local gcc="$dest/$name/bin/$arch-linux-gcc"

    if [ -x "$gcc" ]; then
        say "toolchain present: $name ($("$gcc" -dumpversion))"
    else
        mkdir -p "$dest"
        say "downloading $name ..."
        curl -fL --retry 3 --progress-bar -o "$dest/$name.tar.bz2" "$url"
        tar -C "$dest" -xf "$dest/$name.tar.bz2"
        rm -f "$dest/$name.tar.bz2"
    fi

    local minor
    minor=$(grep -oE '__GLIBC_MINOR__[[:space:]]+[0-9]+' \
        "$dest/$name/$arch-buildroot-linux-gnu/sysroot/usr/include/features.h" | grep -oE '[0-9]+$')
    [ "$minor" -le "${max#2.}" ] || die "$name has glibc 2.$minor, above the ceiling $max"
    say "  glibc 2.$minor (ceiling $max)"
}

# ---- pinned tarballs --------------------------------------------------------
# dx_fetch_cached <file> <url> <sha256>
#
# Into deps/cache/<file>, downloaded again unless it is the pinned one; the
# path printed.
dx_fetch_cached() {
    local file="$1" url="$2" sha="$3"
    local tar="$DX_DEPS/cache/$file"
    mkdir -p "$DX_DEPS/cache"
    if [ ! -f "$tar" ] || ! echo "$sha  $tar" | sha256sum -c --status; then
        say "downloading $file ..."
        curl -fL --retry 3 --progress-bar -o "$tar.part" "$url"
        mv "$tar.part" "$tar"
    fi
    echo "$sha  $tar" | sha256sum -c --status || die "$tar is not the pinned one ($sha)"
    printf '%s\n' "$tar"
}

# dx_unpack_into <tarball> <dir> <path>
#
# The tarball's one top folder becomes <dir>, replacing it: unpacked beside it
# first (tar takes any compression), and refused unless it holds <path>.
dx_unpack_into() {
    local tar="$1" dir="$2" need="$3"
    mkdir -p "$(dirname "$dir")"
    local tmp; tmp="$(mktemp -d "$(dirname "$dir")/.unpack.XXXXXX")"
    tar -C "$tmp" -xf "$tar"
    local top; top="$(ls "$tmp")"
    if [ -z "$top" ] || [ "$(printf '%s\n' "$top" | wc -l)" != 1 ] || [ ! -e "$tmp/$top/$need" ]; then
        rm -rf "$tmp"
        die "$tar holds no one folder with $need"
    fi
    rm -rf "$dir"
    mv "$tmp/$top" "$dir"
    rmdir "$tmp"
}

# ---- buildroot SDKs ---------------------------------------------------------
# dx_fetch_buildroot <name> <url> <sha256> <glibc-max>
#
# A Buildroot SDK -- a toolchain and its sysroot, as Godot's
# (github.com/godotengine/buildroot) -- into deps/toolchains/<name>: the
# tarball checked against its pinned SHA256, unpacked, relocated to where it
# is (relocate-sdk.sh, once), and refused when its own glibc is above the
# ceiling, as dx_fetch_bootlin refuses one.
dx_fetch_buildroot() {
    local name="$1" url="$2" sha="$3" max="$4"
    local dir="$DX_DEPS/toolchains/$name"

    if [ -x "$dir/relocate-sdk.sh" ] && [ -f "$dir/.dx-relocated" ]; then
        say "toolchain present: $name"
    else
        local tar; tar="$(dx_fetch_cached "$name.tar.bz2" "$url" "$sha")"
        dx_unpack_into "$tar" "$dir" relocate-sdk.sh
        (cd "$dir" && ./relocate-sdk.sh >/dev/null) || die "$name would not relocate"
        touch "$dir/.dx-relocated"
    fi

    local features minor
    features="$(ls "$dir"/*/sysroot/usr/include/features.h | head -n 1)"
    minor=$(grep -oE 'define[[:space:]]+__GLIBC_MINOR__[[:space:]]+[0-9]+' "$features" | grep -oE '[0-9]+$')
    [ "$minor" -le "${max#2.}" ] || die "$name has glibc 2.$minor, above the ceiling $max"
    say "  glibc 2.$minor (ceiling $max)"
}

# ---- llvm-mingw -------------------------------------------------------------
# dx_fetch_llvm_mingw <tag> <sha256>
#
# llvm-mingw (github.com/mstorsjo/llvm-mingw): Clang, LLD and mingw-w64 on the
# UCRT, a cross toolchain for Windows that runs here, into
# deps/toolchains/llvm-mingw-<tag>-ucrt-ubuntu-22.04-x86_64. Its release is
# checked against the SHA256 the port pins, then a C and a C++ program built
# with it statically must import none of its own DLLs (libc++, libunwind,
# winpthread): its programs need Windows' alone. No glibc to hold it to: it
# is a tool of this machine's, linking nothing of it into its programs.
dx_fetch_llvm_mingw() {
    local tag="$1" sha="$2"
    local name="llvm-mingw-$tag-ucrt-ubuntu-22.04-x86_64"
    local dir="$DX_DEPS/toolchains/$name"
    if [ -f "$dir/.dx-ready" ]; then
        say "toolchain present: $name"
        return 0
    fi
    local tar
    tar="$(dx_fetch_cached "$name.tar.xz" "https://github.com/mstorsjo/llvm-mingw/releases/download/$tag/$name.tar.xz" "$sha")"
    dx_unpack_into "$tar" "$dir" bin/x86_64-w64-mingw32-clang
    local tmp; tmp="$(mktemp -d)"
    printf '#include <stdio.h>\nint main(void) { puts("c"); return 0; }\n' > "$tmp/c.c"
    printf '%s\n' '#include <filesystem>' '#include <thread>' \
        'int main() { std::thread t([] {}); t.join(); return std::filesystem::exists(".") ? 0 : 1; }' > "$tmp/cxx.cpp"
    "$dir/bin/x86_64-w64-mingw32-clang" -static -o "$tmp/c.exe" "$tmp/c.c" || die "$name builds no C program"
    "$dir/bin/x86_64-w64-mingw32-clang++" -std=c++20 -static -o "$tmp/cxx.exe" "$tmp/cxx.cpp" ||
        die "$name builds no C++ program"
    local imports
    imports="$("$dir/bin/llvm-readobj" --coff-imports "$tmp/c.exe" "$tmp/cxx.exe")" || die "$name builds no PE program"
    rm -rf "$tmp"
    if grep -qiE 'Name: (libc\+\+|libunwind|libwinpthread)' <<< "$imports"; then
        die "$name links its own runtime DLLs into a static program"
    fi
    touch "$dir/.dx-ready"
    say "toolchain ready: $name ($("$dir/bin/x86_64-w64-mingw32-clang" --version | head -n 1))"
}

# ---- a repository at one commit ----------------------------------------------
# dx_fetch_git <url> <commit> <dir>
#
# The tree of a repository that publishes nothing else to pin (xsdk and the
# libraries ported to it), at one whole commit id, into <dir>: that commit
# alone fetched, no history, checked out detached with its submodules, and
# refused unless HEAD is it. A <dir> at another commit moves to this one; what
# a build left in the tree stays.
dx_fetch_git() {
    local url="$1" commit="$2" dir="$3"
    [[ "$commit" =~ ^[0-9a-f]{40}$ ]] || die "dx_fetch_git takes a whole commit id, not '$commit'"
    if [ -e "$dir/.git" ] && [ "$(git -C "$dir" rev-parse HEAD 2>/dev/null)" = "$commit" ]; then
        say "source present: ${dir##*/} at ${commit:0:12}"
        return 0
    fi
    if [ ! -e "$dir/.git" ]; then
        mkdir -p "$dir"
        git -C "$dir" init -q
        git -C "$dir" remote add origin "$url"
    fi
    say "fetching ${dir##*/} at ${commit:0:12} ..."
    git -C "$dir" fetch -q --depth 1 origin "$commit" || die "$url has no commit $commit"
    git -C "$dir" checkout -q --detach FETCH_HEAD
    [ "$(git -C "$dir" rev-parse HEAD)" = "$commit" ] || die "$dir is not at $commit"
    if [ -f "$dir/.gitmodules" ]; then
        git -C "$dir" submodule update -q --init --depth 1 --recursive || die "${dir##*/}'s submodules would not fetch"
    fi
}

# ---- xsdk --------------------------------------------------------------------
# dx_fetch_xsdk <commit>
#
# xsdk (github.com/xenosworks/xsdk), the Xbox 360's homebrew SDK, at one
# commit, in deps/toolchains/xsdk-<commit's first 12>, and the cross toolchain
# its tools/toolchain/build.sh builds from the sources that script pins (GCC,
# binutils and newlib for powerpc-xsdk-elf) in
# deps/toolchains/xsdk-gcc-<hash of tools/toolchain/>: another xsdk commit
# takes the same toolchain until that script or its patches change. A build
# needs about 10 GB while it runs and keeps 1.5 GB; its own checks end it. Then
# the SDK's library and the host's shader compiler are built in place (the
# toolchain file links build/libxsdk.a from the checkout), and a C++20 title
# with a thread, an exception and std::filesystem, built through xsdk's CMake
# toolchain file, must come out as a .xex. Sets what dx_xsdk_paths sets.
dx_fetch_xsdk() {
    local commit="$1"
    dx_fetch_git https://github.com/xenosworks/xsdk.git "$commit" "$DX_DEPS/toolchains/xsdk-${commit:0:12}"
    dx_xsdk_paths "$commit"
    local hash="${DX_XSDK_GCC##*-}" work="${DX_XSDK_SRC%/src}"
    if [ -f "$DX_XSDK_GCC/.dx-ready" ]; then
        say "toolchain present: xsdk-gcc-$hash"
        # A toolchain built before the prefix kept newlib's notice
        if [ ! -f "$DX_XSDK_NEWLIB" ] && compgen -G "$work/src/newlib-*.tar.gz" >/dev/null; then
            dx_xsdk_newlib_notice "$work"
        fi
    else
        say "building xsdk's toolchain into deps/toolchains/xsdk-gcc-$hash (10 GB while it builds) ..."
        if ! PREFIX="$DX_XSDK_GCC" WORK="$work" bash "$DX_XSDK/tools/toolchain/build.sh" >&2; then
            # The step that failed wrote its output to its own log: the newest
            local newest
            newest="$(ls -t "$work/logs"/*.log 2>/dev/null | head -n 1 || true)"
            if [ -n "$newest" ]; then
                say "the end of ${newest##*/}:"
                tail -40 "$newest" >&2
            fi
            die "xsdk's toolchain did not build -- its logs: $work/logs"
        fi
        dx_xsdk_newlib_notice "$work"
        touch "$DX_XSDK_GCC/.dx-ready"
        # The sources' archives stay, for a rebuild; their trees and the build go.
        rm -rf "$work/build"
        find "$work/src" -mindepth 1 -maxdepth 1 -type d -exec rm -rf {} +
        say "toolchain ready: $("$DX_XSDK_GCC/bin/powerpc-xsdk-elf-gcc" --version | head -n 1)"
    fi
    if [ ! -f "$DX_XSDK/build/.dx-ready" ] || [ "$(cat "$DX_XSDK/build/.dx-ready")" != "$hash" ]; then
        say "building xsdk's library ..."
        local tc="$DX_XSDK_GCC/bin/powerpc-xsdk-elf-"
        make -C "$DX_XSDK" -j"$(nproc)" TOOLCHAIN="$tc" build/libxsdk.a build/host/libxsc.so >&2 ||
            die "xsdk's library did not build"
        local tmp; tmp="$(mktemp -d)"
        printf '%s\n' 'cmake_minimum_required(VERSION 3.25)' 'project(dx_check CXX)' \
            'find_package(Threads REQUIRED)' 'add_executable(dx_check main.cpp)' \
            'target_compile_features(dx_check PRIVATE cxx_std_20)' \
            'target_link_libraries(dx_check PRIVATE Threads::Threads)' 'xsdk_add_xex(dx_check)' > "$tmp/CMakeLists.txt"
        printf '%s\n' '#include <filesystem>' '#include <stdexcept>' '#include <thread>' \
            'int main() {' '    int r = 1;' \
            '    std::thread t([&] { try { throw std::runtime_error("x"); } catch (const std::exception &) { r = 0; } });' \
            '    t.join();' '    return std::filesystem::exists("game:\\") ? r : 1;' '}' > "$tmp/main.cpp"
        cmake -S "$tmp" -B "$tmp/build" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$DX_XSDK/cmake/xsdk.cmake" \
            -DXSDK_TOOLCHAIN="$DX_XSDK_GCC" >"$tmp/log" 2>&1 && cmake --build "$tmp/build" >>"$tmp/log" 2>&1 ||
            { tail -30 "$tmp/log" >&2; die "xsdk builds no C++ title through CMake"; }
        [ -s "$tmp/build/dx_check.xex" ] || die "xsdk's C++ title came out as no .xex"
        rm -rf "$tmp"
        echo "$hash" > "$DX_XSDK/build/.dx-ready"
    fi
}

# dx_xsdk_paths <commit>: where dx_fetch_xsdk puts xsdk at that commit, built
# or not. DX_XSDK, the SDK's checkout; DX_XSDK_GCC, its toolchain's prefix;
# DX_XSDK_SRC, the archives of the toolchain's sources; DX_XSDK_NEWLIB,
# newlib's notice, kept in the prefix from its archive, so the prefix alone
# (CI's cache of it) is enough to stage a title.
dx_xsdk_paths() {
    DX_XSDK="$DX_DEPS/toolchains/xsdk-${1:0:12}"
    [ -d "$DX_XSDK/tools/toolchain" ] || die "no xsdk at ${1:0:12} -- scripts/dx.sh deps xbox360"
    local hash
    hash="$(cd "$DX_XSDK/tools/toolchain" && cat build.sh ./*.patch | sha256sum | cut -c1-12)"
    DX_XSDK_GCC="$DX_DEPS/toolchains/xsdk-gcc-$hash"
    DX_XSDK_SRC="$DX_DEPS/toolchains/.xsdk-gcc-$hash.work/src"
    DX_XSDK_NEWLIB="$DX_XSDK_GCC/share/licenses/newlib/COPYING.NEWLIB"
}

# dx_xsdk_newlib_notice <work folder>: newlib's COPYING.NEWLIB, from its
# source archive in the toolchain build's work folder, into the prefix
# (DX_XSDK_NEWLIB).
dx_xsdk_newlib_notice() {
    local newlib
    newlib="$(find "$1/src" -maxdepth 1 -name 'newlib-*.tar.gz' 2>/dev/null | sort | head -n 1 || true)"
    [ -n "$newlib" ] ||
        die "no newlib archive in $1/src for its notice -- remove ${DX_XSDK_GCC##*/} to build the toolchain again"
    mkdir -p "$(dirname "$DX_XSDK_NEWLIB")"
    tar -xOzf "$newlib" "$(basename "$newlib" .tar.gz)/COPYING.NEWLIB" > "$DX_XSDK_NEWLIB.part" ||
        die "no COPYING.NEWLIB in $newlib"
    mv "$DX_XSDK_NEWLIB.part" "$DX_XSDK_NEWLIB"
}

# ---- Wine -------------------------------------------------------------------
# The Windows port's programs and tests run here under a Proton build's own
# wine, as the engine's harness runs the original (DXEngine's tools/dxcap.sh):
# DX_PROTON names the build in Steam's compatibility tools (default
# "Proton-CachyOS Latest"), and its prefix is build/windows-x86_64/prefix
# (DX_WINEPREFIX another), made on first use.
dx_wine() {
    local w="$HOME/.local/share/Steam/compatibilitytools.d/${DX_PROTON:-Proton-CachyOS Latest}/files/bin/wine"
    [ -x "$w" ] || die "no Proton wine at $w (DX_PROTON names a build in ~/.local/share/Steam/compatibilitytools.d)"
    printf '%s\n' "$w"
}

dx_wine_prefix() { printf '%s\n' "${DX_WINEPREFIX:-$DX_ROOT/build/windows-x86_64/prefix}"; }

# dx_wine_ready: the prefix, made if missing -- by wineboot without Mono or
# Gecko, which nothing here needs, and with no crash dialog -- and given
# vkd3d's libraries, which Proton's wined3d, under its d3d11 and dxgi, imports
# and a bare wineboot's prefix lacks.
dx_wine_ready() {
    local wine prefix
    wine="$(dx_wine)"
    prefix="$(dx_wine_prefix)"
    if [ ! -f "$prefix/system.reg" ]; then
        say "making the Wine prefix $prefix ($("$wine" --version 2>/dev/null))"
        mkdir -p "$(dirname "$prefix")"
        env -u WAYLAND_DISPLAY WINEPREFIX="$prefix" WINEDEBUG=-all \
            WINEDLLOVERRIDES="winemenubuilder.exe=d;mscoree,mshtml=" "$wine" wineboot -i >/dev/null 2>&1 || true
        env WINEPREFIX="$prefix" "${wine%/wine}/wineserver" -w || true
        [ -f "$prefix/system.reg" ] || die "wineboot made no prefix at $prefix"
        env WINEPREFIX="$prefix" WINEDEBUG=-all "$wine" reg add 'HKCU\Software\Wine\WineDbg' \
            /v ShowCrashDialog /t REG_DWORD /d 0 /f >/dev/null 2>&1 || true
        env WINEPREFIX="$prefix" "${wine%/wine}/wineserver" -w || true
    fi
    local vkd3d="${wine%/bin/wine}/lib/vkd3d" arch dir f
    for arch in x86_64:system32 i386:syswow64; do
        dir="$prefix/drive_c/windows/${arch#*:}"
        for f in "$vkd3d/${arch%%:*}-windows"/libvkd3d*.dll; do
            [ -f "$f" ] || die "no vkd3d libraries in $vkd3d"
            [ -f "$dir/${f##*/}" ] || cp "$f" "$dir/"
        done
    done
}

# dx_wine_run <program> [args]: in the prefix, with nothing reaching the
# desktop's menus or file associations (winemenubuilder off), on its X display.
dx_wine_run() {
    local overrides="winemenubuilder.exe=d"
    [ -z "${WINEDLLOVERRIDES:-}" ] || overrides="$overrides;$WINEDLLOVERRIDES"
    env -u WAYLAND_DISPLAY WINEPREFIX="$(dx_wine_prefix)" WINEDEBUG="${WINEDEBUG:--all}" \
        WINEDLLOVERRIDES="$overrides" "$(dx_wine)" "$@"
}

# dx_winpath <absolute path>: Wine's name for it, Z: being the root.
dx_winpath() { printf 'Z:%s' "${1//\//\\}"; }

# dx_wine_dxvk: Proton's DXVK -- D3D11 on Vulkan -- in the prefix beside
# Wine's own d3d11 and dxgi, which stay the default: a run takes DXVK's with
# WINEDLLOVERRIDES="d3d11,dxgi=n,b".
dx_wine_dxvk() {
    local wine dxvk dir f
    wine="$(dx_wine)"
    dxvk="${wine%/bin/wine}/lib/wine/dxvk/x86_64-windows"
    dir="$(dx_wine_prefix)/drive_c/windows/system32"
    for f in d3d11.dll dxgi.dll; do
        [ -f "$dxvk/$f" ] || die "no DXVK $f in $dxvk"
        cmp -s "$dxvk/$f" "$dir/$f" || cp "$dxvk/$f" "$dir/$f"
    done
}

# dx_abi_args <port.cmake>: what the branch's scripts/check-abi.sh takes for
# the port -- --max <glibc> for a ceiling (DXL_PORT_GLIBC_MAX), --windows
# <version> for Windows' floor (DXL_PORT_WINDOWS_MIN) -- or nothing.
dx_abi_args() {
    local v
    v=$(sed -n 's/^[[:space:]]*set(DXL_PORT_GLIBC_MAX[[:space:]]\{1,\}\([0-9.]\{1,\}\))/\1/p' "$1" | head -n 1)
    if [ -n "$v" ]; then
        printf -- '--max %s\n' "$v"
        return 0
    fi
    v=$(sed -n 's/^[[:space:]]*set(DXL_PORT_WINDOWS_MIN[[:space:]]\{1,\}\([0-9.]\{1,\}\))/\1/p' "$1" | head -n 1)
    [ -z "$v" ] || printf -- '--windows %s\n' "$v"
}

# ---- Debian packages --------------------------------------------------------
# dx_sha256_is <file> <sha256>: whether the file is there with that SHA256.
dx_sha256_is() { [ -f "$1" ] && echo "$2  $1" | sha256sum -c --status; }

# The suites the ports' sysroots take packages from, each pinned: its Packages
# index's SHA256, unpacked, and a snapshot.debian.org time that holds that
# index for good, fetched from where the mirror's has moved on (a point
# release), so a sysroot's packages come back byte for byte. To move a pin,
# take the mirror's index's SHA256 and today's snapshot time.
DX_DEBIAN_SNAPSHOT="20261107T000000Z"
dx_debian_index_sha256() {
    case "$1/$2" in
        bookworm/amd64) echo 515e692f2c4121c6fcec444ef100cc18f79a991910615f3a88c8b7becfc94d2f ;;
        bookworm/arm64) echo c7c883a61f348283050d3a754e7c8119117c4019bf65da804c78fdae315866f1 ;;
        buster/amd64)   echo de275fb3da615c712042dc81ca78648cfb4e2dbc621b086dbd7ba76f919999ee ;;
        buster/arm64)   echo e9ac25a14f19f4800a6e7d4eaba7a6ec5e80f6f23f11f1146c7cbc5e571ef708 ;;
        *) return 1 ;;
    esac
}

# dx_fetch_debs <dest> <suite> <arch> <package>...
#
# Downloads each package (resolved through the suite's Packages index, so no
# version numbers are hardcoded) and unpacks its data into <dest>, the way
# dpkg would lay it out. The index is the pinned one (dx_debian_index_sha256):
# the mirror's while it is, else the snapshot's; each package is the one with
# the SHA256 the index gives, fetched again where the cached one is not, from
# the snapshot where the mirror has it no more. Downloads are cached in
# deps/cache/, each kept only once it is whole and checked (a .part file until
# then). A suite gone to Debian's archive (buster) is fetched from there.
dx_fetch_debs() {
    local dest="$1" suite="$2" arch="$3"; shift 3
    local mirror="https://deb.debian.org/debian"
    local snapshot="https://snapshot.debian.org/archive/debian/$DX_DEBIAN_SNAPSHOT"
    case "$suite" in buster|stretch|jessie)
        mirror="https://archive.debian.org/debian"
        snapshot="https://snapshot.debian.org/archive/debian-archive/$DX_DEBIAN_SNAPSHOT/debian" ;;
    esac
    local want
    want="$(dx_debian_index_sha256 "$suite" "$arch")" || die "no pinned $suite/$arch index (scripts/lib/common.sh)"
    local cache="$DX_DEPS/cache/debian-$suite-$arch"
    mkdir -p "$cache" "$dest"
    local from
    if ! dx_sha256_is "$cache/Packages" "$want"; then
        for from in "$mirror" "$snapshot"; do
            say "fetching the $suite/$arch package index from $from ..."
            if curl -fsSL --retry 3 "$from/dists/$suite/main/binary-$arch/Packages.xz" | xz -d > "$cache/Packages.part" &&
                dx_sha256_is "$cache/Packages.part" "$want"; then
                mv "$cache/Packages.part" "$cache/Packages"
                break
            fi
            say "  not the pinned index"
        done
        rm -f "$cache/Packages.part"
        dx_sha256_is "$cache/Packages" "$want" || die "no $suite/$arch package index with the pinned SHA256 $want"
    fi
    local pkg file sum deb tmp
    for pkg in "$@"; do
        file="" sum=""
        read -r file sum < <(awk -v p="$pkg" '
            $1 == "Package:" { if (hit && f != "") exit; hit = ($2 == p) }
            hit && $1 == "Filename:" { f = $2 }
            hit && $1 == "SHA256:" { s = $2 }
            END { if (f != "") print f, s }' "$cache/Packages") || true
        [ -n "$file" ] && [ -n "$sum" ] || die "no package $pkg in $suite/$arch"
        deb="$cache/$(basename "$file")"
        if ! dx_sha256_is "$deb" "$sum"; then
            say "  $pkg <- $(basename "$file")"
            for from in "$mirror" "$snapshot"; do
                if curl -fsSL --retry 3 -o "$deb.part" "$from/$file" && dx_sha256_is "$deb.part" "$sum"; then
                    mv "$deb.part" "$deb"
                    break
                fi
            done
            rm -f "$deb.part"
            dx_sha256_is "$deb" "$sum" || die "could not fetch $pkg with the SHA256 its index gives ($sum)"
        fi
        tmp="$(mktemp -d)"
        (cd "$tmp" && ar x "$deb")
        tar -C "$dest" -xf "$tmp"/data.tar.*
        rm -rf "$tmp"
    done
}

# ---- Arch Linux packages (pinned headers, host tools) -----------------------
# dx_fetch_arch_pkg <dest> <name> <version> <arch> <sha256> [path in the package]...
#   e.g. dx_fetch_arch_pkg "$tmp" vulkan-headers 1:1.4.357.0-1 any 2f6c34cc...
#
# Unpacks one exact package version from archive.archlinux.org, which keeps
# every version ever published, the package's file the one with its pinned
# SHA256 -- so a header set pinned by version comes back byte for byte. Only
# the paths given are unpacked (usr/include by default). Downloads are cached
# in deps/cache/, kept once whole and checked, as dx_fetch_debs's.
dx_fetch_arch_pkg() {
    local dest="$1" name="$2" ver="$3" arch="$4" sha="$5"; shift 5
    local file="$name-$ver-$arch.pkg.tar.zst"
    local cache="$DX_DEPS/cache/archlinux"
    mkdir -p "$cache" "$dest"
    if ! dx_sha256_is "$cache/$file" "$sha"; then
        say "  $name $ver"
        curl -fsSL --retry 3 -o "$cache/$file.part" \
            "https://archive.archlinux.org/packages/${name:0:1}/$name/${file//:/%3A}" || die "could not fetch $name $ver"
        dx_sha256_is "$cache/$file.part" "$sha" || { rm -f "$cache/$file.part"; die "$file is not the pinned one ($sha)"; }
        mv "$cache/$file.part" "$cache/$file"
    fi
    tar -C "$dest" --zstd -xf "$cache/$file" "${@:-usr/include}"
}

# ---- a launcher branch's vendored sources ------------------------------------
# dx_fetch_src <deps.lock> [name]...
#
# The sources a launcher branch's cmake/deps.lock pins, each by version and
# SHA256, into deps/cache/src, where its vendored build reads them with no
# network: every one, or the names given. One already there with the pinned
# hash is kept.
dx_fetch_src() {
    local lock="$1"; shift
    local dest="$DX_DEPS/cache/src" name ver file sum url w want
    mkdir -p "$dest"
    while read -r name ver file sum url; do
        case "$name" in ''|'#'*) continue ;; esac
        if [ $# -gt 0 ]; then
            want=0
            for w in "$@"; do [ "$w" != "$name" ] || want=1; done
            [ "$want" = 1 ] || continue
        fi
        if [ -s "$dest/$file" ] && echo "$sum  $dest/$file" | sha256sum -c --status; then
            say "source present: $file"
            continue
        fi
        say "downloading $file ..."
        curl -fL --retry 3 --progress-bar -o "$dest/$file.part" "$url"
        if ! echo "$sum  $dest/$file.part" | sha256sum -c --status; then
            rm -f "$dest/$file.part"
            die "$file is not the one $lock pins (SHA256 $sum)"
        fi
        mv "$dest/$file.part" "$dest/$file"
    done < "$lock"
}
