using Test: @testset, @test

using UnionFind

using aoc2026

const test1 = """
...#..
......
F...F.
L..7..
......
...#..
"""

const test2 = """
..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........
"""

function parse_input(lines::AbstractVector{<:AbstractString})
    return convert(Matrix{Char}, lines)
end

const costs = Dict(
    '.' => 0,
    '#' => 0,
    '|' => 2,
    '-' => 3,
    'F' => 5,
    '7' => 7,
    'L' => 11,
    'J' => 13,
)

function cost(B::Matrix)::Integer
    return sum(pairs(IndexCartesian(), B)) do (i, v)
        return costs[v] * (1 + (i[1] - 1) + 1000 * (i[2] - 1))
    end
end

const U = CI(-1, 0)
const D = CI(1, 0)
const L = CI(0, -1)
const R = CI(0, 1)

# neighbor info: [blocked, connected]
function conn(b::Char, d::CI)::Vector{Int}
    b == '.' && return [0, 0]
    b == '#' && return [1, 0]
    d == U && return [b ∈ ['-', 'L', 'J'], b ∈ ['|', 'F', '7']]
    d == D && return [b ∈ ['-', 'F', '7'], b ∈ ['|', 'L', 'J']]
    d == L && return [b ∈ ['|', 'J', '7'], b ∈ ['-', 'F', 'L']]
    d == R && return [b ∈ ['|', 'L', 'F'], b ∈ ['-', '7', 'J']]
    @assert 0
    return 0
end

function connector(connected)::Char
    @assert length(connected) == 2
    [U, L] ⊆ connected && return 'J'
    [U, R] ⊆ connected && return 'L'
    [U, D] ⊆ connected && return '|'
    [D, L] ⊆ connected && return '7'
    [D, R] ⊆ connected && return 'F'
    @assert [L, R] ⊆ connected
    return '-'
end

function find_fixed!(f::Function, K::Vector{CI})
    i = findfirst(K) do i
        (blocked, connected) = sum(d -> f(i, d), neighbors4)
        return blocked == 2 || connected == 2
    end
    i === nothing && return nothing
    (i, _) = (K[i], deleteat!(K, i))
    return i
end

function connected_neighbors(neighbors::Vector{Vector{Int}})::Vector{CI}
    connected = findall(c -> c[2] == 1, neighbors)
    if length(connected) < 2
        local blocked = findall(c -> c[1] == 1, neighbors)
        connected = setdiff(eachindex(neighbors4), blocked)
    end
    return neighbors4[connected]
end

function q1(B0::Matrix)::Int
    B = grow(B0, '#')
    K = findall(==('.'), B)

    while true
        i = find_fixed!((i, d) -> conn(B[i + d], d), K)
        i === nothing && break
        neighbors = map(d -> conn(B[i + d], d), neighbors4)
        connected = connected_neighbors(neighbors)
        B[i] = connector(connected)
    end

    B0 .= shrink(B)
    return cost(B0)
end

function q2(B0::Matrix)::Int
    B = grow(B0, '#')
    LIs = LinearIndices(B)

    UF = UnionFinder(lastindex(B))
    for i in keys(B)
        B[i] == '#' && continue
        for d in neighbors4
            if conn(B[i + d], d)[2] == 1
                union!(UF, LIs[i], LIs[i + d])
            end
        end
    end

    function conn_disjoint(i, d)
        return if B[i] == '.' && B[i + d] == '.'
            # two unknowns are blocked if they are in the same wire
            [find!(UF, LIs[i]) == find!(UF, LIs[i + d]), 0]
        else
            conn(B[i + d], d)
        end
    end

    K = findall(==('.'), B)
    while !isempty(K)
        if length(K) <= 2
            i = pop!(K)
            neighbors = map(d -> conn(B[i + d], d), neighbors4)
        else
            i = find_fixed!((i, d) -> conn_disjoint(i, d), K)
            neighbors = map(d -> conn_disjoint(i, d), neighbors4)
        end
        connected = connected_neighbors(neighbors)
        for d in connected
            union!(UF, LIs[i], LIs[i + d])
        end
        B[i] = connector(connected)
    end

    B0 .= shrink(B)
    return cost(B0)
end

if !isinteractive()
    @testset begin
        local lines1 = split(test1, '\n'; keepempty = false)
        local input1 = parse_input(lines1)
        @test q1(input1) == 290521
        @test q2(input1) == 662985

        local lines2 = split(test2, '\n'; keepempty = false)
        local input2 = parse_input(lines2)
        @test q1(input2) == 1853455
        @test q2(input2) == 2663193
    end

    @time begin
        local lines = readlines(replace(@__FILE__, ".jl" => ".in"))
        local input = parse_input(lines)
        println("Q1: ", q1(input))
        println("Q2: ", q2(input))
    end
end
