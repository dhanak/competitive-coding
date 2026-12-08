using Test: @testset, @test

using aoc2026

const test = """
Seed: abcde
Password start: 60
Password length: 8
"""

function parse_input(lines::AbstractVector{<:AbstractString})
    (seed, start, length) = lines
    seed = split(seed, ' ')[2]
    start = parse(Int, split(start, ' ')[3])
    length = parse(Int, split(length, ' ')[3])
    return (; seed, start, length)
end

function q1(input)
    L = length(input.seed)
    function letter(at::Integer)::Char
        while at > L
            n = (at - L)
            # r: round which produces this character
            r = round(Int, (sqrt(1 + 8n) - 1) / 2, RoundUp)
            # n0: last character of the rth round
            n0 = r * (r + 1) ÷ 2
            @assert n0 >= n
            at = r + n0 - n
        end
        return input.seed[at]
    end
    return join(letter.(range(input.start; length = input.length)))
end

q2(input) = q1((; input..., start = input.start + 100000000000000))

if !isinteractive()
    @testset begin
        local lines = split(test, '\n'; keepempty = false)
        local input = parse_input(lines)
        @test q1(input) == "dceacbed"
        @test q2(input) == "edebcaac"
    end

    @time begin
        local lines = readlines(replace(@__FILE__, ".jl" => ".in"))
        local input = parse_input(lines)
        println("Q1: ", q1(input))
        println("Q2: ", q2(input))
    end
end
