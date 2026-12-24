# MWORKS Syslab 2026b / Julia / Flux 0.14
# 在 Syslab 中运行。默认读取同目录 mnist 文件夹内的 IDX 文件。
# 也可以将环境变量 MNIST_DIR 指向已有的 IDX 文件所在文件夹。

using Flux, Random, Printf

const DIGITS = 0:9

function mnist_file(dir, filename)
    path = joinpath(dir, filename)
    isfile(path) || error("找不到 MNIST 文件：", path, "。请检查 IDX 数据目录。")
    return path
end

read_be32(io) = Int(ntoh(read(io, UInt32)))

function load_mnist(dir, prefix, expected_count)
    image_path = mnist_file(dir, prefix * "-images-idx3-ubyte")
    label_path = mnist_file(dir, prefix * "-labels-idx1-ubyte")
    input = open(image_path) do io
        header = ntuple(_ -> read_be32(io), 4)
        header == (2051, expected_count, 28, 28) || error("无效的 MNIST 图像头：", image_path)
        pixels = read(io)
        length(pixels) == 28 * 28 * expected_count || error("MNIST 图像文件长度有误")
        # IDX 以行优先存储，故 Julia 张量的前两维依次为图像宽、高。
        reshape(Float32.(pixels) ./ 255f0, 28, 28, 1, expected_count)
    end
    labels = open(label_path) do io
        header = ntuple(_ -> read_be32(io), 2)
        header == (2049, expected_count) || error("无效的 MNIST 标签头：", label_path)
        digits = read(io)
        length(digits) == expected_count || error("MNIST 标签文件长度有误")
        all(in(DIGITS), digits) || error("发现超出 0–9 范围的标签")
        Flux.onehotbatch(digits, DIGITS)
    end
    return input, labels
end

function build_model()
    return Chain(
        Conv((3, 3), 1 => 8, relu),
        MaxPool((2, 2)),                     # 28 → 26 → 13
        Conv((3, 3), 8 => 16, relu),
        MaxPool((2, 2)),                     # 13 → 11 → 5
        Conv((3, 3), 16 => 32, relu; pad=1),
        MaxPool((2, 2)),                     # 5 → 5 → 2
        Flux.flatten,                       # 2 × 2 × 32 = 128
        Dense(128, 64, relu),
        Dropout(0.25),
        Dense(64, 10),
    )
end

function accuracy(model, batches)
    correct, total = 0, 0
    for (images, labels) in batches
        predicted = Flux.onecold(model(images), DIGITS)
        actual = Flux.onecold(labels, DIGITS)
        correct += count(predicted .== actual)
        total += length(actual)
    end
    return correct / total
end

function run_experiment(; epochs=5, batch_size=128, seed=2026)
    Random.seed!(seed)
    data_dir = get(ENV, "MNIST_DIR", joinpath(@__DIR__, "mnist"))
    train_data = load_mnist(data_dir, "train", 60_000)
    test_data = load_mnist(data_dir, "t10k", 10_000)
    train_batches = Flux.DataLoader(train_data; batchsize=batch_size, shuffle=true)
    train_eval = Flux.DataLoader(train_data; batchsize=batch_size)
    test_eval = Flux.DataLoader(test_data; batchsize=batch_size)
    model = build_model()
    @assert size(model(zeros(Float32, 28, 28, 1, 2))) == (10, 2)
    optimizer = Flux.setup(Flux.Adam(0.001), model)

    @printf("Julia %s | Flux %s | CPU | Julia threads %d\n", VERSION, pkgversion(Flux), Threads.nthreads())
    @printf("Train %d | Test %d | Params %d | Seed %d\n", size(train_data[1], 4),
            size(test_data[1], 4), sum(length, Flux.trainables(model)), seed)
    metrics_path = joinpath(@__DIR__, "mnist_accuracy.csv")
    open(metrics_path, "w") do metrics
        println(metrics, "epoch,train_accuracy_pct,test_accuracy_pct,gap_pp")
        for epoch in 1:epochs
            Flux.trainmode!(model)
            for (images, labels) in train_batches
                gradient = Flux.gradient(model) do current_model
                    Flux.logitcrossentropy(current_model(images), labels)
                end
                Flux.update!(optimizer, model, only(gradient))
            end

            Flux.testmode!(model)
            train_pct = 100 * accuracy(model, train_eval)
            test_pct = 100 * accuracy(model, test_eval)
            gap = train_pct - test_pct
            @printf("Epoch %d | Train %.4f%% | Test %.4f%% | Gap %+.4f pp\n",
                    epoch, train_pct, test_pct, gap)
            @printf(metrics, "%d,%.6f,%.6f,%.6f\n", epoch, train_pct, test_pct, gap)
            flush(metrics)
            flush(stdout)
        end
    end

    images, labels = test_data
    probabilities = Flux.softmax(model(images[:, :, :, 1:1]); dims=1)
    predicted = only(Flux.onecold(probabilities, DIGITS))
    actual = only(Flux.onecold(labels[:, 1:1], DIGITS))
    @printf("Sample 1 | Target %d | Prediction %d | Confidence %.6f%%\n",
            actual, predicted, 100 * maximum(probabilities))
    println("Probabilities (0–9): ", vec(probabilities))
    println("Metrics: ", metrics_path)
    return model
end

run_experiment()
