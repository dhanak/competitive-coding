using Test: @testset, @test

using aoc2026

const test = """
acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359
"""

abstract type Op end

struct Add <: Op
    v::Int
end

struct Subtract <: Op
    v::Int
end

struct Condition <: Op
    cmp::Function
    v::Int
    then::Op
end

function parse_input(lines::AbstractVector{<:AbstractString})
    return map(lines) do line
        @assert line[1:6] == "acc = "
        line = line[7:end]
        (cmd, cond...) = split(line, " if ")
        (a, op, b) = match(r"(acc|-?[0-9]+) ([+-]) (acc|-?[0-9]+)", cmd)
        cmd = if op == "+"
            @assert a == "acc"
            Add(parse(Int, b))
        else
            @assert b == "acc"
            Subtract(parse(Int, a))
        end
        return if isempty(cond)
            cmd
        else
            (op, c) = match(r"acc ([<>]) (-?[0-9]+)", only(cond))
            Condition(op == "<" ? (<) : (>), parse(Int, c), cmd)
        end
    end
end

exec(acc::Int, cmd::Add) = acc + cmd.v
exec(acc::Int, cmd::Subtract) = cmd.v - acc
exec(acc::Int, cmd::Condition) = cmd.cmp(acc, cmd.v) ? exec(acc, cmd.then) : acc

q1(program) = reduce(exec, program; init = 2026)

const Ints = Vector{Pair{Int, Int}}

function revex(accs::Ints, cmd::Add)
    return [a - cmd.v => b - cmd.v for (a, b) in accs]
end

function revex(accs::Ints, cmd::Subtract)
    return [cmd.v - b => cmd.v - a for (a, b) in reverse(accs)]
end

function revex(accs::Ints, cmd::Condition)
    keep = Ints()
    for acc in accs
        a = cmd.cmp(acc.first, cmd.v)
        b = cmd.cmp(acc.second, cmd.v)
        if !a && !b
            push!(keep, acc)
        elseif a && !b
            @assert cmd.cmp == (<)
            push!(keep, cmd.v => acc.second)
        elseif !a && b
            @assert cmd.cmp == (>)
            push!(keep, acc.first => cmd.v)
        end
    end

    change = Ints()
    for acc in revex(accs, cmd.then)
        a = cmd.cmp(acc.first, cmd.v)
        b = cmd.cmp(acc.second, cmd.v)
        if a && b
            push!(change, acc)
        elseif a && !b
            @assert cmd.cmp == (<)
            push!(change, acc.first => cmd.v - 1)
        elseif !a && b
            @assert cmd.cmp == (>)
            push!(change, cmd.v + 1 => acc.second)
        end
    end

    return merge_intervals!(keep, change)
end

function q2(program)
    accs = reduce(revex, reverse(program); init = [2026 => 2026])
    @assert is_intervals(accs)
    return sum([b - a + 1 for (a, b) in accs])
end

if !isinteractive()
    @testset begin
        local lines = split(test, '\n'; keepempty = false)
        local input = parse_input(lines)
        @test q1(input) == 3545
        @test q2(input) == 40
    end

    @time begin
        local lines = readlines(replace(@__FILE__, ".jl" => ".in"))
        local input = parse_input(lines)
        println("Q1: ", q1(input))
        println("Q2: ", q2(input))
    end
end
