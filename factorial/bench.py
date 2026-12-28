#!/usr/bin/env python3
"""Compares factorial in lang3, C, Haskell, Rust, Go, Java, C#, JavaScript
and Python. Runs build.sh first, which compiles only what has changed.

Every program reads n, then how many rounds of factorial n to do.

1. The whole program with one round, which is mostly starting a process.
2. The time for one call of factorial: how much longer many rounds take than one.

Give "programs" or "calls" to run only one of them.
"""
import math
import os
import statistics
import subprocess
import sys
import time

os.chdir(os.path.dirname(os.path.abspath(__file__)))
PY = sys.executable

PROGRAMS = {
    "C": ["build/factorial_c"],
    "C, overflow checked": ["build/factorial_c_checked"],
    "lang3": ["build/factorial_l3"],
    "Haskell": ["build/factorial_hs"],
    "Rust": ["build/factorial_rs"],
    "Rust, overflow checked": ["build/factorial_rs_checked"],
    "Go": ["build/factorial_go"],
    "Java": ["java", "-cp", "build", "factorial_java"],
    "C#": ["dotnet", "build/cs/factorial_cs.dll"],
    "JavaScript": ["node", "factorial_js.js"],
    "JavaScript, BigInt": ["node", "factorial_js.js", "bigint"],
    "Python, math.factorial": [PY, "factorial_py.py", "builtin"],
    "Python": [PY, "factorial_py.py"],
}
RUNS = 200
REPEATS = 7
N = 18  # the most that fits in the 53 bits of a JavaScript Number
EXPECTED = f"Result: {math.factorial(N)}\n"
SECONDS = 0.5  # at least this long for each timing of many rounds
MEMORY_RUNS = 5
GNU_TIME = "/usr/bin/time"


def pin():
    """Keep to the fast cores, on Linux, if they differ. Not to only one of them, as
    Go, Java and Node have threads of their own, and start more slowly on one."""
    if not hasattr(os, "sched_setaffinity"):
        return
    try:
        with open("/sys/devices/cpu_core/cpus") as f:  # Intel's fast cores
            ranges = [r.split("-") for r in f.read().strip().split(",")]
        fast = {c for r in ranges for c in range(int(r[0]), int(r[-1]) + 1)}
        os.sched_setaffinity(0, fast & os.sched_getaffinity(0))
    except (OSError, ValueError):
        return  # they're all the same, or none of the fast ones are allowed
    print(f"Pinned to the fast cores, {sorted(os.sched_getaffinity(0))}\n")


def run(cmd, stdin=""):
    """Seconds taken, peak memory in bytes, and what it wrote."""
    start = time.perf_counter()
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
    p.stdin.write(stdin)
    p.stdin.close()
    out = p.stdout.read()
    _, status, usage = os.wait4(p.pid, 0)
    taken = time.perf_counter() - start
    p.stdout.close()
    p.returncode = os.waitstatus_to_exitcode(status)
    if p.returncode != 0:
        sys.exit(f"{cmd} failed with {p.returncode}")
    memory = usage.ru_maxrss * (1 if sys.platform == "darwin" else 1024)
    return taken, memory, out


def timed(cmd, rounds):
    taken, memory, out = run(cmd, f"{N}\n{rounds}\n")
    assert EXPECTED in out, (cmd, out)
    return taken, memory


def peak_memory(cmd):
    """Peak memory in bytes, on Linux. A process's ru_maxrss there starts from the
    peak of the one that launched it, so this has GNU time launch it, which is
    smaller than any of the programs, where Python is larger than most."""
    p = subprocess.run([GNU_TIME, "-f", "%M", *cmd], input=f"{N}\n1\n",
                       capture_output=True, text=True, check=True)
    assert EXPECTED in p.stdout, (cmd, p.stdout)
    return int(p.stderr.split()[-1]) * 1024


def whole_programs():
    results = {name: [] for name in PROGRAMS}
    for i in range(RUNS + 5):
        for name, cmd in PROGRAMS.items():  # interleaved, so noise is shared
            result = timed(cmd, 1)
            if i >= 5:
                results[name].append(result)
    print(f"Whole program, one round, {RUNS} runs\n")
    print(f"{'':24}{'median ms':>10}{'min ms':>10}{'peak MB':>10}")
    for name, rs in results.items():
        times = [t * 1e3 for t, _ in rs]
        if sys.platform != "linux":
            memory = f"{statistics.median(m for _, m in rs) / 1e6:.1f}"
        elif os.path.exists(GNU_TIME):
            memory = f"{statistics.median(peak_memory(PROGRAMS[name]) for _ in range(MEMORY_RUNS)) / 1e6:.1f}"
        else:
            memory = "?"  # needs GNU time
        print(f"{name:24}{statistics.median(times):10.2f}{min(times):10.2f}{memory:>10}")


def calls():
    rounds = {}
    for name, cmd in PROGRAMS.items():
        for _ in range(3):
            timed(cmd, 1)  # macOS is slow to run a new binary the first time
        n = 1000
        while timed(cmd, n)[0] < SECONDS:
            n *= 2
        rounds[name] = n
    results = {name: [] for name in PROGRAMS}
    for _ in range(REPEATS):
        for name, cmd in PROGRAMS.items():
            few, many = timed(cmd, 1)[0], timed(cmd, rounds[name])[0]
            results[name].append((many - few) / (rounds[name] - 1) * 1e9)
    fastest = statistics.median(results["C"])
    print(f"\nOne call of factorial {N}, {REPEATS} timings\n")
    print(f"{'':24}{'median ns':>10}{'min ns':>10}{'vs C':>10}")
    for name, ts in sorted(results.items(), key=lambda r: statistics.median(r[1])):
        m = statistics.median(ts)
        print(f"{name:24}{m:10.2f}{min(ts):10.2f}{m / fastest:9.1f}x")


if subprocess.run(["./build.sh"]).returncode != 0:
    sys.exit("bench.py: the build failed")
for language, built, compiler in [
    ("Rust", "build/factorial_rs_checked", "rustc"),
    ("C#", "build/cs/factorial_cs.dll", "dotnet"),
]:
    if not os.path.exists(built):
        print(f"Leaving out {language}, as there's no {compiler}\n")
        PROGRAMS = {name: cmd for name, cmd in PROGRAMS.items() if not name.startswith(language)}
pin()
if "calls" not in sys.argv:
    whole_programs()
if "programs" not in sys.argv:
    calls()
