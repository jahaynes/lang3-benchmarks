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

// The next line of stdin, or null at the end.
let pending = "";
const chunk = Buffer.alloc(4096);
function readLine() {
    let end;
    while ((end = pending.indexOf("\n")) < 0) {
        const size = fs.readSync(0, chunk);
        if (size === 0)
            return null;
        pending += chunk.toString("utf8", 0, size);
    }
    const line = pending.slice(0, end);
    pending = pending.slice(end + 1);
    return line;
}

function repeated(f, n, rounds) {
    let x = n; // see factorial.l3
    for (let k = 0; k < rounds; k++)
        x = f(x < n ? x : n);
    return x;
}

const bigint = process.argv.includes("bigint");
const n = Number(readLine());
for (let line; (line = readLine()) !== null; ) {
    const rounds = Number(line);
    const result = bigint ? repeated(factorialBigInt, BigInt(n), rounds) : repeated(factorial, n, rounds);
    fs.writeSync(1, `Result: ${result}\n`);
}
