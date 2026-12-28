const fs = require("fs");

// A Number is a float. It's exact for these factorials up to 22, and a BigInt always is.
function factorial(n) {
    let result = 1;
    for (let i = 2; i <= n; i++)
        result *= i;
    return result;
}

function factorialBigInt(n) {
    let result = 1n;
    for (let i = 2n; i <= n; i++)
        result *= i;
    return result;
}

const [n, rounds] = fs.readFileSync(0, "utf8").split("\n").map(Number);

function repeated(f, n) {
    let x = n; // see factorial.l3
    for (let k = 0; k < rounds; k++)
        x = f(x < n ? x : n);
    return x;
}

const result = process.argv.includes("bigint") ? repeated(factorialBigInt, BigInt(n)) : repeated(factorial, n);
console.log(`Result: ${result}`);
