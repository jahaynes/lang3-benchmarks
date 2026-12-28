#:property PublishAot=false

long n = long.Parse(Console.ReadLine()!);
long rounds = long.Parse(Console.ReadLine()!);
long x = n; // see factorial.l3
for (long k = 0; k < rounds; k++)
    x = Factorial(Math.Min(n, x));
Console.WriteLine($"Result: {x}");

static long Factorial(long n)
{
    long result = 1;
    for (long i = 2; i <= n; i++)
        result *= i;
    return result;
}
