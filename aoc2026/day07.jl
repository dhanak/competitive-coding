using Test: @testset, @test

using aoc2026

const test = """
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
"""

function parse_input(lines::AbstractVector{<:AbstractString})
    return rules = map(lines) do line
        (point, loc) = split(line, " is ")
        point = Symbol(point)
        if startswith(loc, "at ")
            at = CI(parse.(Int, split(loc[4:end], ','))...)
            return point => (:at, at)
        elseif startswith(loc, "between ")
            (a, and, b) = Symbol.(split(loc[9:end], ' '))
            @assert and == :and
            return point => (:between, a, b)
        else
            (delta, from, other) = split(loc, ' ')
            @assert from == "from"
            delta = CI(parse.(Int, split(delta, ','))...)
            return point => (:from, delta, Symbol(other))
        end
    end
end


function q1(rules)
    rules = Dict(rules)
    coords = Dict{Symbol, CI}()
    function at(point::Symbol)::CI
        return get!(coords, point) do
            rule = rules[point]
            if rule[1] == :at
                return rule[2]
            elseif rule[1] == :between
                return CI((at(rule[2]) + at(rule[3])).I .÷ 2)
            else
                @assert rule[1] == :from
                return rule[2] + at(rule[3])
            end
        end
    end
    return join(at(:SHOVEL).I, ',')
end

function q2(rules)
    points = reduce(rules; init = []) do points, (point, rule)
        pts = [point]
        if rule[1] == :between
            append!(pts, rule[2:3])
        elseif rule[1] == :from
            push!(pts, rule[3])
        end
        return union!(points, pts)
    end |> enumerate .|> reverse |> Dict

    at(n::Int) = [2n - 1, 2n]
    at(p::Symbol) = at(points[p])

    A = fill(0.0, 2 * length(rules), 2 * length(points))
    b = fill(0, 2 * length(rules))

    for (n, (point, rule)) in enumerate(rules)
        i = at(n)
        A[CI.(i, at(point))] .= 1
        if rule[1] == :at
            b[i] .= rule[2].I
        elseif rule[1] == :between
            A[CI.(i, at(rule[2]))] .= -0.5
            A[CI.(i, at(rule[3]))] .= -0.5
            # b[i] .= 0
        else
            @assert rule[1] == :from
            A[CI.(i, at(rule[3]))] .= -1
            b[i] .= rule[2].I
        end
    end

    x = A \ b
    return join(round.(Int, x[at(:X)]), ',')
end

if !isinteractive()
    @testset begin
        local lines = split(test, '\n'; keepempty = false)
        local input = parse_input(lines)
        @test q1(input) == "10185,13797"
    end

    @time begin
        local lines = readlines(replace(@__FILE__, ".jl" => ".in"))
        local input = parse_input(lines)
        println("Q1: ", q1(input))
        println("Q2: ", q2(input))
    end
end
