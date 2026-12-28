#!/bin/sh
# Builds what has changed into build/. Set L3C or L3_STDLIB if they're somewhere else.
set -e
cd "$(dirname "$0")"

if [ -z "$L3C" ]; then
    # The newest one that stack has built.
    L3C=$(ls -t ../../lang3/.stack-work*/install/*/*/*/bin/l3c 2>/dev/null | head -1)
fi
[ -x "$L3C" ] || { echo "build.sh: no l3c found; run 'stack build codegen' in ../../lang3, or set L3C" >&2; exit 1; }
L3_STDLIB=${L3_STDLIB:-../../lang3-stdlib}

mkdir -p build/obj/factorial

# build OUT SOURCE COMMAND...: runs the command if OUT is missing, or older than its
# source or this script. For lang3, also if it's older than l3c or the stdlib.
build() {
    out=$1 src=$2
    shift 2
    if [ -e "$out" ] && [ ! "$src" -nt "$out" ] && [ ! build.sh -nt "$out" ]; then
        case $src in
            *.l3) [ "$L3C" -nt "$out" ] || [ -n "$(find "$L3_STDLIB" -name '*.l3' -newer "$out")" ] || return 0 ;;
            *) return 0 ;;
        esac
    fi
    echo "building $out"
    "$@" -o "$out" "$src"
    touch "$out" # ghc leaves it alone if only the time of the source changed
}

# javac takes a directory, and names the file after the class.
javac_to() { javac -Xlint:all -d "$(dirname "$2")" "$3"; }

# dotnet takes a directory too, and puts several files there.
dotnet_to() { DOTNET_CLI_TELEMETRY_OPTOUT=1 dotnet build "$3" -c Release -v quiet --nologo -o "$(dirname "$2")"; }

build build/factorial_l3 programs/factorial.l3 "$L3C" -I "$L3_STDLIB"
build build/factorial_c programs/factorial_c.c clang -O2 -Wall
build build/factorial_c_checked programs/factorial_c.c clang -O2 -Wall -DCHECKED
build build/factorial_hs programs/factorial_hs.hs ghc -v0 -O2 -Wall -outputdir build/obj/factorial
build build/factorial_go programs/factorial_go.go go build
build build/factorial_java.class programs/factorial_java.java javac_to
# Bench.hs leaves these out if they're not built.
if command -v rustc >/dev/null; then
    build build/factorial_rs programs/factorial_rs.rs rustc -C opt-level=3
    build build/factorial_rs_checked programs/factorial_rs.rs rustc -C opt-level=3 -C overflow-checks=on
fi
if command -v dotnet >/dev/null; then
    build build/cs/factorial_cs.dll programs/factorial_cs.cs dotnet_to
fi
