#!/bin/sh
# Builds what has changed, then runs Bench.hs, which says what it can be given.
set -e
cd "$(dirname "$0")"
./build.sh
stack build

# On Linux, keep to four CPUs, and fast ones if they differ. With more, a small
# program spends most of its time waiting for an idle one to wake up. With fewer,
# Java starts more slowly, as it has threads of its own.
if command -v taskset >/dev/null; then
    cpus=$(cat /sys/devices/cpu_core/cpus 2>/dev/null || cat /sys/devices/system/cpu/online)
    last=${cpus##*[-,]}
    if [ "$last" -ge 3 ]; then
        echo "Pinned to CPUs $((last - 3))-$last"
        exec taskset -c "$((last - 3))-$last" stack exec bench -- "$@"
    fi
fi
exec stack exec bench -- "$@"
