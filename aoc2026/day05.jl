using Test: @testset, @test

using aoc2026

const test = "[9] [*9] [/2] [1->9] [oct] [bksp]"

abstract type Button end

struct Append <: Button
    v::Int
end

struct Multiply <: Button
    v::Int
end

struct Divide <: Button
    v::Int
end

struct Replace <: Button
    from::Char
    to::Char
end

struct Oct <: Button end

struct Bksp <: Button end

apply(v::Int, op::Append) = v * 10 + op.v
apply(v::Int, op::Multiply) = v * op.v
apply(v::Int, op::Divide) = v ÷ op.v
apply(v::Int, op::Replace) = parse(Int, replace(string(v), op.from => op.to))
apply(v::Int, op::Oct) = parse(Int, string(v; base = 8))
apply(v::Int, op::Bksp) = v ÷ 10

function parse_input(lines::AbstractVector{<:AbstractString})
    return map(split(only(lines), ' ')) do btn
        @assert btn[1] == '[' && btn[end] == ']'
        if btn[2] == '*'
            return Multiply(parse(Int, btn[3:(end - 1)]))
        elseif btn[2] == '/'
            return Divide(parse(Int, btn[3:(end - 1)]))
        elseif btn[2:(end - 1)] == "oct"
            return Oct()
        elseif btn[2:(end - 1)] == "bksp"
            return Bksp()
        elseif length(btn) == 6 && btn[3:4] == "->"
            return Replace(btn[2], btn[5])
        else
            return Append(parse(Int, btn[2:(end - 1)]))
        end
    end
end

function q1(btns)
    values = [0]
    for _ in 1:3
        values = reduce(values; init = values) do values, v
            return values ∪ map(btn -> apply(v, btn), btns)
        end
    end
    return sum(values)
end

function q2(btns)
    values = [0]
    for v in values
        new_values = map(btn -> apply(v, btn), btns)
        filter!(<(10000), new_values)
        union!(values, new_values)
    end
    return sum(values)
end

if !isinteractive()
    @testset begin
        local lines = split(test, '\n'; keepempty = false)
        local input = parse_input(lines)
        @test q1(input) == 4268
        @test q2(input) == 35332647
    end

    @time begin
        local lines = readlines(replace(@__FILE__, ".jl" => ".in"))
        local input = parse_input(lines)
        println("Q1: ", q1(input))
        println("Q2: ", q2(input))
    end
end
