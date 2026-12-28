module Main (main) where

import Control.Monad (unless)
import System.IO     (hFlush, isEOF, stdout)

factorial :: Int -> Int
factorial n = product [1 .. n]

main :: IO ()
main = readLn >>= serve

serve :: Int -> IO ()
serve n = do
    end <- isEOF
    unless end $ do
        rounds <- readLn
        putStrLn ("Result: " ++ show (repeated n rounds n))
        hFlush stdout
        serve n

-- See factorial.l3.
repeated :: Int -> Int -> Int -> Int
repeated _ 0 x = x
repeated n rounds x = repeated n (rounds - 1) (factorial (min n x))
