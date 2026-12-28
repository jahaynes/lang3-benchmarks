{-# LANGUAGE LambdaCase #-}

-- | Compares factorial in lang3 and other languages, with Criterion. Run it with
-- bench.sh, which builds everything first.
--
-- Every program reads n, then lines that each have how many rounds of factorial n
-- to do, and answers each line before it reads the next.
--
-- 1. calls: one call of factorial. Criterion chooses how many rounds to ask of a
--    program that's already running, and fits a line through the times, so what it
--    costs to ask isn't counted.
-- 2. programs: the whole program with one round, which is mostly starting a process.
--
-- Give "calls" or "programs" to run only one of them. Anything after that is for
-- Criterion: see bench.sh calls --help. The reports are in reports/.
module Main (main) where

import Control.DeepSeq       (NFData (..))
import Control.Monad         (unless)
import Criterion.Main        (Benchmark, bench, defaultConfig, defaultMainWith, envWithCleanup, toBenchmarkable, whnfIO)
import Criterion.Types       (Config (..))
import Data.Int              (Int64)
import Data.List             (isPrefixOf)
import System.Directory      (createDirectoryIfMissing, doesFileExist)
import System.Environment    (getArgs, withArgs)
import System.Exit           (ExitCode (..), die)
import System.IO             (BufferMode (..), Handle, hClose, hGetLine, hPutStrLn, hSetBuffering)
import System.Process        (CreateProcess (..), ProcessHandle, StdStream (..), createProcess, proc, waitForProcess)

data Program = Program { name :: String, command :: FilePath, arguments :: [String] }

programs :: [Program]
programs =
    [ Program "C"                      "build/factorial_c"          []
    , Program "C, overflow checked"    "build/factorial_c_checked"  []
    , Program "lang3"                  "build/factorial_l3"         []
    , Program "Haskell"                "build/factorial_hs"         []
    , Program "Rust"                   "build/factorial_rs"         []
    , Program "Rust, overflow checked" "build/factorial_rs_checked" []
    , Program "Go"                     "build/factorial_go"         []
    , Program "Java"                   "java"                       ["-cp", "build", "factorial_java"]
    , Program "C#"                     "dotnet"                     ["build/cs/factorial_cs.dll"]
    , Program "JavaScript"             "node"                       ["programs/factorial_js.js"]
    , Program "JavaScript, BigInt"     "node"                       ["programs/factorial_js.js", "bigint"]
    , Program "Python, math.factorial" "python3"                    ["programs/factorial_py.py", "builtin"]
    , Program "Python"                 "python3"                    ["programs/factorial_py.py"]
    ]

-- | The most whose factorial fits in the 53 bits of a JavaScript Number.
n :: Integer
n = 18

main :: IO ()
main = do
    present <- withoutMissing "Rust" "build/factorial_rs_checked" programs
           >>= withoutMissing "C#" "build/cs/factorial_cs.dll"
    createDirectoryIfMissing True "reports"
    let calls = report "calls" "One call of factorial" (map call present)
        whole = report "programs" "Whole program, one round" (map wholeProgram present)
    getArgs >>= \case
        "calls"    : rest -> withArgs rest calls
        "programs" : rest -> withArgs rest whole
        []                -> calls >> whole
        _                 -> die "usage: bench.sh [calls|programs [CRITERION OPTION]...]"

-- | build.sh doesn't build these if there's no compiler for them.
withoutMissing :: String -> FilePath -> [Program] -> IO [Program]
withoutMissing language built ps = do
    present <- doesFileExist built
    unless present $ putStrLn ("Leaving out " <> language <> ", as it's not built")
    pure [ p | p <- ps, present || not (language `isPrefixOf` name p) ]

-- | Runs them, and writes reports/FILE.html.
report :: FilePath -> String -> [Benchmark] -> IO ()
report file title benchmarks = do
    putStrLn ("\n" <> title <> "\n")
    defaultMainWith defaultConfig { reportFile = Just ("reports/" <> file <> ".html") } benchmarks

call :: Program -> Benchmark
call p = envWithCleanup (start p) stop $ \running ->
    bench (name p) (toBenchmarkable (ask running))

wholeProgram :: Program -> Benchmark
wholeProgram p = bench (name p) . whnfIO $ do
    running <- launch p
    ask running 1
    stop running

data Running = Running { input :: Handle, output :: Handle, process :: ProcessHandle }

instance NFData Running where
    rnf (Running i o p) = i `seq` o `seq` p `seq` ()

launch :: Program -> IO Running
launch p = createProcess (proc (command p) (arguments p)) { std_in = CreatePipe, std_out = CreatePipe } >>= \case
    (Just i, Just o, _, h) -> do
        hSetBuffering i LineBuffering
        hPutStrLn i (show n)
        pure (Running i o h)
    _ -> die ("couldn't start " <> name p)

-- | With enough rounds done for a JIT to have started on them. Criterion does more.
start :: Program -> IO Running
start p = do
    running <- launch p
    ask running 10000
    pure running

-- | Have it do that many rounds, and check the answer.
ask :: Running -> Int64 -> IO ()
ask running rounds = do
    hPutStrLn (input running) (show rounds)
    answer <- hGetLine (output running)
    unless (answer == "Result: " <> show (product [1 .. n])) $ die ("wrong answer: " <> answer)

stop :: Running -> IO ()
stop running = do
    hClose (input running)
    exit <- waitForProcess (process running)
    hClose (output running)
    case exit of
        ExitSuccess   -> pure ()
        ExitFailure c -> die ("a program failed with " <> show c)
