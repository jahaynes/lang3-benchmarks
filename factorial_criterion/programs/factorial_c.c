#include <inttypes.h>
#include <stdio.h>

static int64_t factorial(int64_t n) {
    int64_t result = 1;
    for (int64_t i = 2; i <= n; i++) {
#ifdef CHECKED // traps on overflow, as lang3's Int does
        if (__builtin_mul_overflow(result, i, &result))
            __builtin_trap();
#else
        result *= i;
#endif
    }
    return result;
}

int main(void) {
    int64_t n, rounds;
    if (scanf("%" SCNd64, &n) != 1) {
        fprintf(stderr, "expected a number\n");
        return 1;
    }
    while (scanf("%" SCNd64, &rounds) == 1) {
        int64_t x = n; // see factorial.l3
        for (int64_t k = 0; k < rounds; k++)
            x = factorial(x < n ? x : n);
        printf("Result: %" PRId64 "\n", x);
        fflush(stdout);
    }
    return 0;
}
