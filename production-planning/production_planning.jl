using TyOptimization
using TyMath

function production_plan()
    profit = [12.0, 18.0, 14.0, 22.0, 16.0]
    A = [2.0 1 3 1 2;
         1.0 3 1 2 1;
         3.0 1 2 2 1;
         1.0 2 1 3 2;
         1.0 0 0 0 0;
         0.0 0 0 -1 0]
    b = [120.0, 100, 90, 110, 20, -10]
    x, fval, flag = linprog(-profit, A, b, [], [], zeros(5), [])
    @assert flag > 0 && all(x .>= -1e-7) && all(A * x .<= b .+ 1e-7)

    # 非负对偶权重给出任意可行排产的利润上界。
    y = [0.0, 1, 11 / 3, 17 / 3, 0, 13 / 3]
    @assert all(y .>= 0) && all(A' * y .>= profit .- 1e-7)
    @assert isapprox(sum(b .* y), -fval; atol=1e-7, rtol=0)

    println("P1–P5 产量（件）= ", x)
    println("最大利润（元）= ", -fval)
    println("M1、M2、M3、总工时用量 = ", A[1:4, :] * x)
    println("六条约束松弛量 = ", b - A * x)
    println("linprog 退出标志 = ", flag)
    return x, -fval
end

production_plan()
