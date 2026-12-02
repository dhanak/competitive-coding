using Test: @testset, @test

using StatsBase: countmap

using aoc2026

const waypoints = "roygbv"
const L = length(waypoints)
const wpi = Dict(c => i - 1 for (i, c) in enumerate(waypoints))

function q1(program::AbstractString)::Int
    (; i) = foldl(program; init = (i = 0, m = 0)) do s, c
        m = wpi[c]
        i = s.i + m - s.m + (m <= s.m ? L : 0)
        return (; i, m)
    end
    return i
end

function q2(program::AbstractString)::Int
    M = [wpi[c] == 0 ? L : wpi[c] for c in program]
    M = sort!(collect(countmap(M)); rev = true)
    (; i) = foldl(M; init = (i = 0, m = L)) do s, (m, c)
        i = s.i + (L + m - s.m) + L * (c - 1)
        return (; i, m)
    end
    return i
end

if !isinteractive()
    @testset begin
        @test q1("obbvb") == 16
        @test q1("roygbv") == 11
        @test q1("vbgyor") == 30
        @test q1("vvvvvv") == 35

        @test q2("rybryb") == 32
        @test q2("vrvbvg") == 33
        @test q2("groovyyoyo") == 55
        @test q2("roygbvroygbvroygbv") == 103
    end

    @time begin
        local lines = readlines(replace(@__FILE__, ".jl" => ".in"))
        local input = only(lines)
        println("Q1: ", q1(input))
        println("Q2: ", q2(input))
    end
end
