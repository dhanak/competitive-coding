using Test: @testset, @test

using Graphs: Edge, SimpleGraph, add_edge!, common_neighbors,
    degree, neighbors, rem_edge!, vertices

using aoc2026

const test = """
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
"""

function parse_input(lines::AbstractVector{<:AbstractString})
    edges = []
    for line in lines
        (from, tos) = split(line, '-')
        from = parse(Int, from)
        for to in parse.(Int, split(tos, ','))
            push!(edges, from => to)
        end
    end
    return untangle(SimpleGraph(Edge.(edges)))
end

function untangle(g)
    N² = count(n -> degree(g, n) > 0, vertices(g))
    N = isqrt(N²)
    @assert isodd(N)

    M = fill(0, N, N)
    i = CI(1, 1)
    d = CI(1, 0)
    c = CI(N ÷ 2 + 1, N ÷ 2 + 1)
    M[i] = findfirst(v -> degree(g, v) == 2, vertices(g))

    while i != c
        ns = setdiff(neighbors(g, M[i]), M[(i .+ neighbors4) ∩ keys(M)])

        if i + d ∉ keys(M) || M[i + d] != 0
            d = CI(-d[2], d[1])
        end
        i += d
        @assert M[i] == 0

        filter!(ns) do n
            new = setdiff(neighbors(g, n), M[(i .+ neighbors4) ∩ keys(M)])
            return length(new) <= 2
        end
        @assert length(ns) == 1 || (i == CI(2, 1) && length(ns) == 2)
        @assert ns[1] ∉ M
        M[i] = ns[1]
    end
    return M
end

q1(M) = M[end ÷ 2 + 1, end ÷ 2 + 1]

function q2(M, v, is)
    (i1, i2, i3) = CI.(reverse.(is))
    for r in 1:8
        (n1, n2, n3) = [findfirst(==(i), M) for i in 1:3]
        if i1 + (n2 - n1) == i2 && i1 + (n3 - n1) == i3
            return join(reverse((findfirst(==(v), M) - n1 + i1).I), ",")
        end
        M = rotr90(M)
        if r == 4
            M = M[end:-1:1, :]
        end
    end
    return nothing
end

if !isinteractive()
    @testset begin
        local lines = split(test, '\n'; keepempty = false)
        local input = parse_input(lines)
        @test q1(input) == 6
        @test q2(input, 7, [(11, 20), (10, 22), (12, 20)]) == "12,22"
    end

    @time begin
        local lines = readlines(replace(@__FILE__, ".jl" => ".in"))
        local input = parse_input(lines)
        println("Q1: ", q1(input))
        println("Q2: ", q2(input, 2026, [(47, 30), (29, 59), (56, 35)]))
    end
end
