using TyPlot
using DelimitedFiles
using Statistics
using Printf

const DATA_PATH = joinpath(@__DIR__, "sse_composite_20260826_20260924.csv")
const POLYNOMIAL_DEGREE = 3
const FORECAST_SESSIONS = 10

"""Read a CSV with `date,close` columns and validate the observations."""
function read_prices(path::AbstractString)
    data, _ = readdlm(path, ',', header=true)
    size(data, 2) == 2 || throw(ArgumentError("CSV must contain date and close columns"))
    size(data, 1) >= 2 || throw(ArgumentError("at least two observations are required"))
    dates = string.(data[:, 1])
    closes = Float64.(data[:, 2])
    all(isfinite, closes) || throw(ArgumentError("closing prices must be finite"))
    return dates, closes
end

"""Fit a degree-`degree` polynomial to normalized positions using least squares."""
function fit_polynomial(t::AbstractVector{<:Real}, values::AbstractVector{<:Real}, degree::Integer)
    length(t) == length(values) || throw(DimensionMismatch("x and y lengths must match"))
    degree >= 0 || throw(ArgumentError("degree must be nonnegative"))
    length(t) > degree || throw(ArgumentError("need more observations than polynomial degree"))
    all(isfinite, t) && all(isfinite, values) || throw(ArgumentError("fit data must be finite"))
    design = [x^power for x in t, power in 0:degree]
    return design \ values
end

polynomial_value(coefficients, x) =
    sum(coefficients[power + 1] * x^power for power in 0:length(coefficients)-1)

function fit_metrics(actual, fitted)
    residual_sum = sum((actual .- fitted) .^ 2)
    total_sum = sum((actual .- mean(actual)) .^ 2)
    rmse = sqrt(residual_sum / length(actual))
    r_squared = iszero(total_sum) ? NaN : 1 - residual_sum / total_sum
    return rmse, r_squared
end

function plot_history_and_forecast(dates, closes, fitted, forecast)
    n = length(closes)
    figure()
    plot(1:n, closes; linewidth=2)
    hold("on")
    plot(1:n, fitted, "--r"; linewidth=2)
    plot((n + 1):(n + length(forecast)), forecast, "-og")
    hold("off")
    legend(["Observed close", "Polynomial fit", "Illustrative extrapolation"])
    title("Historical Closes and Polynomial Extrapolation")
    xlabel("Trading session")
    ylabel("Index close")
    grid("on")
    indices = unique(round.(Int, range(1, n; length=min(6, n))))
    xticks(indices)
    xticklabels(dates[indices])
    xtickangle(30)
end

function plot_degree_comparison(closes, normalized_positions, residuals)
    n = length(closes)
    future_positions = [(i - 1) / (n - 1) for i in 1:(n + FORECAST_SESSIONS)]
    figure()
    subplot(2, 1, 1)
    plot(1:n, closes; linewidth=2)
    hold("on")
    styles = ["--", "-.", ":"]
    for (index, degree) in enumerate((1, 3, 6))
        coefficients = fit_polynomial(normalized_positions, closes, degree)
        values = [polynomial_value(coefficients, x) for x in future_positions]
        plot(1:(n + FORECAST_SESSIONS), values, styles[index])
    end
    hold("off")
    legend(["Observed close", "Degree 1", "Degree 3", "Degree 6"])
    title("Polynomial Degree Comparison")
    grid("on")

    subplot(2, 1, 2)
    stem(collect(1:n), residuals)
    title("Residuals for Selected Fit")
    xlabel("Trading session")
    ylabel("Observed minus fitted")
end

function main()
    dates, closes = read_prices(DATA_PATH)
    n = length(closes)
    normalized_positions = [(i - 1) / (n - 1) for i in 1:n]
    coefficients = fit_polynomial(normalized_positions, closes, POLYNOMIAL_DEGREE)
    fitted = [polynomial_value(coefficients, x) for x in normalized_positions]
    rmse, r_squared = fit_metrics(closes, fitted)
    future_positions = [(n + step - 1) / (n - 1) for step in 1:FORECAST_SESSIONS]
    forecast = [polynomial_value(coefficients, x) for x in future_positions]

    @printf("Loaded %d sessions, %s through %s\n", n, first(dates), last(dates))
    @printf("Degree-%d fit: RMSE %.2f, R² %.4f\n", POLYNOMIAL_DEGREE, rmse, r_squared)
    println("Illustrative polynomial extrapolation for the next $FORECAST_SESSIONS sessions:")
    for (step, value) in enumerate(forecast)
        @printf("  Session %2d: %.2f\n", n + step, value)
    end
    println("This curve extends a short historical sample and is not a reliable market forecast.")

    plot_history_and_forecast(dates, closes, fitted, forecast)
    plot_degree_comparison(closes, normalized_positions, closes .- fitted)
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
