module Main (main) where

factorial :: Int -> Int
factorial n = product [1 .. n]

main :: IO ()
main = do
    n <- readLn
    rounds <- readLn
    putStrLn ("Result: " ++ show (repeated n rounds n))

-- See factorial.l3.
repeated :: Int -> Int -> Int -> Int
repeated _ 0 x = x
repeated n rounds x = repeated n (rounds - 1) (factorial (min n x))
