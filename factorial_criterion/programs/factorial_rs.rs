use std::io;

fn factorial(n: i64) -> i64 {
    let mut result = 1;
    let mut i = 2;
    while i <= n {
        result *= i; // panics on overflow if built with overflow-checks, or else wraps
        i += 1;
    }
    result
}

// None at the end of the input.
fn read_int() -> Option<i64> {
    let mut line = String::new();
    let size = io::stdin().read_line(&mut line).expect("couldn't read a line");
    (size > 0).then(|| line.trim().parse().expect("expected a number"))
}

fn main() {
    let n = read_int().expect("expected a number");
    while let Some(rounds) = read_int() {
        let mut x = n; // see factorial.l3
        for _ in 0..rounds {
            x = factorial(x.min(n));
        }
        println!("Result: {x}"); // which flushes at the end of a line
    }
}
