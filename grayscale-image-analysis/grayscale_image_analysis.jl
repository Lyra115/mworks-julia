using TyPlot
using Statistics
using Printf

const IMAGE_PATH = joinpath(@__DIR__, "sample_image.rgb")
const IMAGE_HEIGHT = 787
const IMAGE_WIDTH = 1206
const GRAY_LEVELS = ["0-31", "32-63", "64-95", "96-127",
                     "128-159", "160-191", "192-223", "224-255"]

"""Read interleaved RGB bytes and return an 8-bit grayscale matrix."""
function to_gray255(path::AbstractString; width::Integer=IMAGE_WIDTH,
                    height::Integer=IMAGE_HEIGHT)
    width > 0 && height > 0 || throw(ArgumentError("image dimensions must be positive"))
    isfile(path) || throw(ArgumentError("RGB image file does not exist: $path"))
    bytes = read(path)
    expected_bytes = 3 * width * height
    length(bytes) == expected_bytes ||
        throw(ArgumentError("expected $expected_bytes RGB bytes, found $(length(bytes))"))

    pixels = reshape(bytes, 3, width, height)
    red = Float64.(pixels[1, :, :])
    green = Float64.(pixels[2, :, :])
    blue = Float64.(pixels[3, :, :])
    return round.(Int, 0.299 .* red .+ 0.587 .* green .+ 0.114 .* blue)
end

"""Count grayscale pixels in eight equal-width bins covering 0 through 255."""
function histogram8(gray::AbstractArray{<:Integer})
    counts = zeros(Int, 8)
    for value in gray
        0 <= value <= 255 || throw(ArgumentError("grayscale values must be in 0:255"))
        counts[value ÷ 32 + 1] += 1
    end
    return counts
end

function draw_histogram(counts::AbstractVector{<:Integer})
    length(counts) == 8 || throw(ArgumentError("expected eight histogram bins"))
    sum(counts) > 0 || throw(ArgumentError("cannot plot an empty histogram"))

    figure()
    bar(1:8, counts)
    xticks(collect(1:8))
    xticklabels(GRAY_LEVELS)
    title("8-Bin Grayscale Histogram")
    xlabel("Grayscale range")
    ylabel("Pixel count")
    grid("on")
    for bin in 1:8
        text(bin, counts[bin], string(counts[bin]))
    end

    figure()
    pie(Float64.(counts))
    title("Pixel Share by Grayscale Range")
end

function main()
    gray = to_gray255(IMAGE_PATH)
    counts = histogram8(gray)
    @printf("Image: %d × %d pixels\n", size(gray, 2), size(gray, 1))
    @printf("Grayscale range: %d–%d; mean: %.2f\n",
            minimum(gray), maximum(gray), mean(gray))
    println("Pixels per grayscale range:")
    for (label, count) in zip(GRAY_LEVELS, counts)
        @printf("  %-7s %8d (%5.2f%%)\n", label, count, 100 * count / sum(counts))
    end
    @assert sum(counts) == length(gray)
    draw_histogram(counts)
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
