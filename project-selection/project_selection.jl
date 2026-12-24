using TyOptimization
using TyMath

function investment_plan()
    cost = [18.0, 12, 25, 15, 30, 10, 20, 22]
    benefit = [12.0, 9, 18, 10, 22, 7, 15, 17]
    labor = [12.0, 8, 16, 9, 20, 6, 14, 15]
    A = [cost'; labor']
    limits = [100.0, 60]
    x, fval, flag = intlinprog(-benefit, collect(1:8), A, limits,
                              [], [], zeros(8), ones(8))
    selected = round.(Int, x)
    @assert flag > 0 && isapprox(x, selected; atol=1e-6, rtol=0)
    @assert all(v -> v in (0, 1), selected) && all(A * selected .<= limits)

    # 枚举 256 种组合，核对最优收益并统计并列方案。
    best = -Inf
    winners = Vector{Int}[]
    for bits in Iterators.product(ntuple(_ -> 0:1, length(benefit))...)
        choice = collect(bits)
        all(A * choice .<= limits) || continue
        value = sum(benefit .* choice)
        if value > best
            best = value
            empty!(winners)
        end
        value == best && push!(winners, choice)
    end
    @assert selected in winners && isapprox(-fval, best; atol=1e-6, rtol=0)
    println("求解器 0–1 向量 = ", selected)
    println("最大预期年收益（万元）= ", best)
    for choice in winners
        usage = A * choice
        println("最优项目 = ", findall(==(1), choice),
                "，投资（万元）= ", usage[1], "，人力（人月）= ", usage[2])
    end
    println("intlinprog 退出标志 = ", flag)
    return selected, best
end

investment_plan()
