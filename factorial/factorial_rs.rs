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

fn read_int() -> i64 {
    let mut line = String::new();
    io::stdin().read_line(&mut line).expect("couldn't read a line");
    line.trim().parse().expect("expected a number")
}

fn main() {
    let n = read_int();
    let rounds = read_int();
    let mut x = n; // see factorial.l3
    for _ in 0..rounds {
        x = factorial(x.min(n));
    }
    println!("Result: {x}");
}
