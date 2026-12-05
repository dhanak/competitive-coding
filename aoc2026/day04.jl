using Test: @testset, @test

using aoc2026

const test1 = """
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
"""

const test2 = """
rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r
"""

function parse_input(lines::AbstractVector{<:AbstractString})
    return collect.(lines)
end

function q1(codes::AbstractVector)
    return sum(codes) do code
        L = length(code)
        l0 = max(filter(!=('?'), code) |> unique |> length, 1)
        return l0 - 1 + findfirst(l0:L) do l
            filled = [code; fill('?', l * div(L, l, RoundUp) - L)]
            folded = reshape(filled, l, :)
            return all(eachrow(folded)) do row
                return length(setdiff(unique(row), ['?'])) <= 1
            end
        end
    end
end

q2(codes::AbstractVector) = q1([reduce(vcat, codes)])

if !isinteractive()
    @testset begin
        local lines1 = split(test1, '\n'; keepempty = false)
        local input1 = parse_input(lines1)
        @test q1(input1) == 16

        local lines2 = split(test2, '\n'; keepempty = false)
        local input2 = parse_input(lines2)
        @test q2(input2) == 16
    end

    @time begin
        local lines = readlines(replace(@__FILE__, ".jl" => ".in"))
        local input = parse_input(lines)
        println("Q1: ", q1(input))
        println("Q2: ", q2(input))
    end
end
