using Test: @testset, @test

using StatsBase: countmap

using aoc2026

test = """
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
"""

function parse_input(lines::AbstractVector{<:AbstractString})
    return sort!(collect(countmap(parse.(Int, lines))); by = last)
end

function q1(v)::Int
    return prod([i for (i, _) in v[(end - 2):end]])
end

function q2(v)::Int
    return prod([i for (i, _) in v[1:3]])
end

if !isinteractive()
    @testset begin
        local lines = split(test, '\n'; keepempty = false)
        local input = parse_input(lines)
        @test q1(input) == 186276
        @test q2(input) == 193050
    end

    @time begin
        local lines = readlines(replace(@__FILE__, ".jl" => ".in"))
        local input = parse_input(lines)
        println("Q1: ", q1(input))
        println("Q2: ", q2(input))
    end
end
