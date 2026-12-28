#:property PublishAot=false

long n = long.Parse(Console.ReadLine()!);
while (Console.ReadLine() is string line)
    Console.WriteLine($"Result: {Repeated(n, long.Parse(line))}");

static long Repeated(long n, long rounds)
{
    long x = n; // see factorial.l3
    for (long k = 0; k < rounds; k++)
        x = Factorial(Math.Min(n, x));
    return x;
}

static long Factorial(long n)
{
    long result = 1;
    for (long i = 2; i <= n; i++)
        result *= i;
    return result;
}
