module WhatIsFaster.DestructuringOrFunctionCalls exposing (main)

{-| This benchmark aims to figure out the performance differences between
destructuring data using destructuring syntax and calling a function to do the same thing.

Result: Destructuring is ~4% faster on Firefox and very similar on Chrome.

-}

import Benchmark exposing (Benchmark, describe)
import Benchmark.Runner exposing (BenchmarkProgram, program)


type alias Function =
    { documentation : Maybe {}
    , signature : Maybe {}
    , declaration : Node FunctionImplementation
    }


type alias FunctionImplementation =
    { name : Node String
    , arguments : List {}
    , expression : Node Int
    }


type Node a
    = Node Range a


type alias Range =
    { start : Location, end : Location }


type alias Location =
    { row : Int, column : Int }


empty_range : Range
empty_range =
    { start = { row = 0, column = 0 }
    , end = { row = 0, column = 0 }
    }


node_value : Node a -> a
node_value (Node _ v) =
    v


functionNameUsingFunctionsCalls : Function -> String
functionNameUsingFunctionsCalls function =
    function.declaration
        |> node_value
        |> .name
        |> node_value


functionNameUsingDestructuring : Function -> String
functionNameUsingDestructuring { declaration } =
    let
        (Node _ { name }) =
            declaration

        (Node _ n) =
            name
    in
    n


suite : Benchmark
suite =
    let
        thousandElements : List Function
        thousandElements =
            List.range 1 1000
                |> List.map
                    (\n ->
                        { documentation = Nothing
                        , signature = Nothing
                        , declaration =
                            Node empty_range
                                { name = Node empty_range (String.fromInt n)
                                , arguments = []
                                , expression = Node empty_range n
                                }
                        }
                    )
    in
    Benchmark.compare "Destructuring or function calls"
        "Using function calls"
        (\() -> List.map functionNameUsingFunctionsCalls thousandElements)
        "Using destructuring"
        (\() -> List.map functionNameUsingDestructuring thousandElements)


main : BenchmarkProgram
main =
    program suite
