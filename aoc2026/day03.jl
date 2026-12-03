using Test: @testset, @test

using Combinatorics: combinations
using Base.Iterators: takewhile

using aoc2026

const test1 = """
#.#.#
.....
#.#.#
.....
#.#.#
"""

const test2 = """
#.###
.##.#
##.##
.#.#.
.##.#
"""

function parse_input(lines::AbstractVector{<:AbstractString})
    M = convert(Matrix{Char}, lines)
    return findall(==('#'), M)
end

function q1(v)
    vs = Set(v)
    L = length(v)
    return sum(enumerate(v)) do (i, a)
        bs = takewhile(b -> a[2] == b[2], @view v[(i + 1):end])
        return count(bs) do b
            d = CI(0, b[1] - a[1])
            return [a + d, b + d] ⊆ vs
        end
    end
end

function q2(v)
    vs = Set(v)
    return sum(combinations(v, 2)) do (a, b)
        d = CI(a[2] - b[2], b[1] - a[1])
        return b[1] > a[1] && [a + d, b + d] ⊆ vs
    end
end

if !isinteractive()
    @testset begin
        local lines1 = split(test1, '\n'; keepempty = false)
        local input1 = parse_input(lines1)
        @test q1(input1) == 5

        local lines2 = split(test2, '\n'; keepempty = false)
        local input2 = parse_input(lines2)
        @test q2(input2) == 5
    end

    @time begin
        local lines = readlines(replace(@__FILE__, ".jl" => ".in"))
        local input = parse_input(lines)
        println("Q1: ", q1(input))
        println("Q2: ", q2(input))
    end
end
