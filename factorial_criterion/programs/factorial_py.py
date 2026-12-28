import math
import sys


def factorial(n):
    result = 1
    for i in range(2, n + 1):
        result *= i
    return result


if __name__ == "__main__":
    f = math.factorial if "builtin" in sys.argv else factorial
    n = int(input())
    for line in sys.stdin:
        x = n  # see factorial.l3
        for _ in range(int(line)):
            x = f(min(n, x))
        print(f"Result: {x}", flush=True)
