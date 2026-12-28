package main

import (
	"fmt"
	"io"
)

func factorial(n int64) int64 {
	result := int64(1)
	for i := int64(2); i <= n; i++ {
		result *= i
	}
	return result
}

func main() {
	var n, rounds int64
	if _, err := fmt.Scan(&n); err != nil {
		panic(err)
	}
	for {
		if _, err := fmt.Scan(&rounds); err == io.EOF {
			return
		} else if err != nil {
			panic(err)
		}
		x := n // see factorial.l3
		for k := int64(0); k < rounds; k++ {
			x = factorial(min(n, x))
		}
		fmt.Printf("Result: %d\n", x)
	}
}
