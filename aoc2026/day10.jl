using Test: @testset, @test

using DataStructures

using aoc2026

const test = """
###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################
"""

function parse_input(lines::AbstractVector{<:AbstractString})
    return map(blocks(lines)) do block
        M = convert(Matrix{Char}, block)
        splits = findall(col -> all(==('#'), col), eachcol(M))
        return map(splits[1:(end - 1)], splits[2:end]) do a, b
            maze = M[:, a:b]
            R = only(findall(==('@'), maze))
            S = only(findall(==('S'), maze))
            return (; maze, R, S)
        end
    end
end

function q1(mazes)
    return prod(mazes) do slices
        return sum(slices) do (; maze, R, S)
            C = fill(-1, size(maze))
            Q = [R]
            C[R] = 0
            for i in Q
                i == S && return C[i]
                for j in i .+ neighbors4
                    if maze[j] != '#' && C[j] == -1
                        C[j] = C[i] + 1
                        push!(Q, j)
                    end
                end
            end
            return 0
        end
    end
end

function q2(mazes)
    return prod(mazes) do slices
        Ms = [slice.maze for slice in slices]
        Rs = [slice.R for slice in slices]
        Ss = [slice.S for slice in slices]

        # reverse costs
        Cs = map(Ms, Ss) do M, S
            C = fill(-1, size(M))
            Q = [S]
            C[S] = 0
            for i in Q, j in i .+ neighbors4
                if M[j] != '#' && C[j] == -1
                    C[j] = C[i] + 1
                    push!(Q, j)
                end
            end
            @assert all(>=(0), C[findall(!=('#'), M)])
            return C
        end

        # A*
        h(is) = maximum(getindex.(Cs, is))
        heap = MutableBinaryHeap(Base.By(first), [(h(Rs), 0, Rs)])
        open = Dict(Rs => 1)
        closed = Set()
        while !isempty(heap)
            (_, c, is) = pop!(heap)
            is == Ss && return c
            delete!(open, is)
            push!(closed, is)
            for d in neighbors4
                js = map(Ms, is) do M, i
                    return M[i + d] != '#' ? i + d : i
                end
                js ∈ closed && continue
                f = h(js) + c + 1
                item = (f, c + 1, js)
                n = get(open, js, nothing)
                if n !== nothing
                    f < heap[n][1] && update!(heap, n, item)
                else
                    n = push!(heap, item)
                    open[js] = n
                end
            end
        end
        return 0
    end
end

if !isinteractive()
    @testset begin
        local lines = split(test, '\n')
        local input = parse_input(lines)
        @test q1(input) == 28 * 36 * 48
        @test q2(input) == 21 * 16 * 34
    end

    @time begin
        local lines = readlines(replace(@__FILE__, ".jl" => ".in"))
        local input = parse_input(lines)
        println("Q1: ", q1(input))
        println("Q2: ", q2(input))
    end
end
