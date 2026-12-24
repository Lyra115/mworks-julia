using TyOptimization
using TyMath
using TyPlot

objective(x) = 2x[1]^2 + x[2]^2 - 2x[1] * x[2] - 4x[1]
gradient(x) = [4x[1] - 2x[2] - 4, 2x[2] - 2x[1]]
objective_with_gradient(x) = objective(x), gradient(x)

function gradient_descent(x0, step, iterations)
    x = copy(x0)
    history = [objective(x)]
    for _ in 1:iterations
        x -= step * gradient(x)
        push!(history, objective(x))
    end
    return x, history
end

function nonlinear_optimization()
    x0 = [-1.0, 2.0]
    options_unc = optimoptions(:fminunc, Display="off",
                               SpecifyObjectiveGradient=true, MaxIterations=200)
    x_unc, f_unc, flag_unc, output_unc = fminunc(objective_with_gradient, x0, options_unc)
    x_gd, history = gradient_descent(x0, 0.05, 200)
    options_con = optimoptions(:fmincon, Algorithm="sqp", Display="off",
                               SpecifyObjectiveGradient=true)
    x_con, f_con, flag_con = fmincon(objective_with_gradient, x0, [1.0 1.0], [3.0],
                                    [], [], [], [], nothing, options_con)

    @assert flag_unc > 0 && isapprox(x_unc, [2, 2]; atol=1e-5, rtol=0)
    @assert isapprox(x_gd, [2, 2]; atol=1e-3, rtol=0) && all(diff(history) .<= 1e-12)
    @assert flag_con > 0 && isapprox(x_con, [8 / 5, 7 / 5]; atol=1e-5, rtol=0)
    @assert isapprox(sum(x_con), 3; atol=1e-7, rtol=0)

    println("fminunc: x = ", x_unc, ", f = ", f_unc, ", exitflag = ", flag_unc)
    println("fminunc output = ", output_unc)
    println("梯度下降: x = ", x_gd, ", f = ", last(history))
    for k in (0, 1, 5, 10, 25, 50, 100, 200)
        println("GD ", k, ": ", history[k+1])
    end
    println("fmincon: x = ", x_con, ", f = ", f_con, ", exitflag = ", flag_con)
    println("约束左端 = ", sum(x_con), "，最优值增量 = ", f_con - f_unc)

    figure()
    plot(0:200, history)
    grid("on")
    xlabel("Iteration")
    ylabel("Objective value")
    title("Gradient descent (step size = 0.05)")
    saveas(gcf(), joinpath(@__DIR__, "gradient_descent.png"))
    return nothing
end

nonlinear_optimization()
