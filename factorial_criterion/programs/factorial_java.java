import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;

class factorial_java {
    static long factorial(long n) {
        long result = 1;
        for (long i = 2; i <= n; i++)
            result *= i;
        return result;
    }

    public static void main(String[] args) throws IOException {
        var in = new BufferedReader(new InputStreamReader(System.in));
        long n = Long.parseLong(in.readLine());
        for (String line; (line = in.readLine()) != null; ) {
            System.out.println("Result: " + repeated(n, Long.parseLong(line)));
            System.out.flush();
        }
    }

    static long repeated(long n, long rounds) {
        long x = n; // see factorial.l3
        for (long k = 0; k < rounds; k++)
            x = factorial(Math.min(n, x));
        return x;
    }
}
