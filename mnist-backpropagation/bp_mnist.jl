# BP 神经网络分类 MNIST，比较 1 层和 3 层隐含层。
# 用法：julia bp_mnist.jl [解压后的 IDX 数据目录] [结果目录]
# 默认路径分别为脚本旁的 mnist 和 bp_results。可在 Syslab 中 include 本文件，
# 然后调用 main(["IDX 数据目录", "结果目录"])。训练只依赖 Julia 标准库。

using LinearAlgebra
using Printf
using Random

const SEED = 42
const EPOCHS = 20
const BATCH_SIZE = 256
const LEARNING_RATE = 0.8f0
const MODEL_SIZES = ([784, 128, 10], [784, 128, 64, 32, 10])

read_be_int(io) = Int(ntoh(read(io, UInt32)))

function load_mnist(directory, split)
    image_file = joinpath(directory, "$split-images-idx3-ubyte")
    label_file = joinpath(directory, "$split-labels-idx1-ubyte")
    for path in (image_file, label_file)
        isfile(path) || error("找不到 $(path)。请先解压 MNIST 的 .gz 文件。")
    end
    x = open(image_file, "r") do io
        read_be_int(io) == 2051 || error("图像文件的 IDX 魔数有误：$image_file")
        count = read_be_int(io)
        rows, cols = read_be_int(io), read_be_int(io)
        (rows, cols) == (28, 28) || error("MNIST 图像尺寸应为 28×28")
        pixels = read(io)
        length(pixels) == 784 * count || error("图像数据长度有误：$image_file")
        return reshape(Float32.(pixels) ./ 255f0, 784, count)
    end
    y = open(label_file, "r") do io
        read_be_int(io) == 2049 || error("标签文件的 IDX 魔数有误：$label_file")
        count = read_be_int(io)
        labels = read(io)
        count == length(labels) == size(x, 2) || error("图像和标签数量不一致")
        all(<=(0x09), labels) || error("MNIST 标签应为 0–9")
        return Int.(labels) .+ 1  # 数字 0 对应矩阵第 1 行
    end
    return x, y
end

struct BPNet
    weights::Vector{Matrix{Float32}}
    biases::Vector{Vector{Float32}}
end

function BPNet(sizes, rng)
    weights = [
        (2f0 .* rand(rng, Float32, out, input) .- 1f0) .* sqrt(6f0 / (input + out))
        for (input, out) in zip(sizes[1:end-1], sizes[2:end])
    ]
    return BPNet(weights, [zeros(Float32, out) for out in sizes[2:end]])
end

sigmoid(z) = inv(1f0 + exp(-z))

function forward(net, x)
    layers = length(net.weights)
    activations = Matrix{Float32}[x]
    for layer in 1:(layers-1)
        z = net.weights[layer] * activations[end] .+ net.biases[layer]
        push!(activations, sigmoid.(z))
    end
    logits = net.weights[end] * activations[end] .+ net.biases[end]
    shifted = logits .- maximum(logits; dims=1)
    exp_logits = exp.(shifted)
    log_probs = shifted .- log.(sum(exp_logits; dims=1))
    return activations, log_probs
end

function train_batch!(net, x, y, learning_rate)
    activations, log_probs = forward(net, x)
    delta = exp.(log_probs)
    loss = 0.0
    for (col, label) in enumerate(y)
        loss -= log_probs[label, col]
        delta[label, col] -= 1f0  # 等价于 Softmax 概率减去独热标签
    end
    step = learning_rate / length(y)
    for layer in length(net.weights):-1:1
        # 将误差传给上一层时使用更新前的权重。
        if layer > 1
            previous = activations[layer]
            upstream = (net.weights[layer]' * delta) .* previous .* (1f0 .- previous)
        end
        net.weights[layer] .-= step .* (delta * activations[layer]')
        net.biases[layer] .-= step .* vec(sum(delta; dims=2))
        if layer > 1
            delta = upstream
        end
    end
    return loss
end

function evaluate(net, x, y)
    confusion = zeros(Int, 10, 10)  # 行是真实数字，列是预测数字
    loss = 0.0
    for first in 1:BATCH_SIZE:length(y)
        cols = first:min(first + BATCH_SIZE - 1, length(y))
        _, log_probs = forward(net, x[:, cols])
        for (col, label) in enumerate(view(y, cols))
            loss -= log_probs[label, col]
            predicted = argmax(view(log_probs, :, col))
            confusion[label, predicted] += 1
        end
    end
    return (; accuracy=tr(confusion)/length(y), loss=loss/length(y), confusion)
end

function run_model(sizes, x_train, y_train, x_test, y_test, history, summary, result_dir)
    hidden = length(sizes) - 2
    net = BPNet(sizes, MersenneTwister(SEED))
    rng = MersenneTwister(SEED)
    num_samples = length(y_train)
    for epoch in 1:EPOCHS
        order = randperm(rng, num_samples)
        loss = 0.0
        for first in 1:BATCH_SIZE:num_samples
            batch = view(order, first:min(first + BATCH_SIZE - 1, num_samples))
            loss += train_batch!(net, x_train[:, batch], view(y_train, batch), LEARNING_RATE)
        end
        loss /= num_samples
        @printf(history, "%d,%d,%.9f\n", hidden, epoch, loss)
        @printf("%d 层隐含层 | 第 %02d 轮 | 训练交叉熵 %.5f\n", hidden, epoch, loss)
    end
    train = evaluate(net, x_train, y_train)
    test = evaluate(net, x_test, y_test)
    parameters = sum(length, net.weights) + sum(length, net.biases)
    @printf(summary, "%d,%s,%d,%.9f,%.9f,%.9f,%.9f,%d,%d\n",
        hidden, join(sizes, "-"), parameters, train.loss, train.accuracy,
        test.loss, test.accuracy, tr(test.confusion), length(y_test))
    @printf("%d 层隐含层 | 训练准确率 %.2f%% | 测试准确率 %.2f%%\n",
        hidden, 100 * train.accuracy, 100 * test.accuracy)
    open(joinpath(result_dir, "confusion_$(hidden)hidden.csv"), "w") do io
        println(io, "actual/predicted,", join(0:9, ","))
        for digit in 0:9
            println(io, digit, ",", join(test.confusion[digit+1, :], ","))
        end
    end
    return nothing
end

function main(args=ARGS)
    length(args) <= 2 || error("用法：julia bp_mnist.jl [数据目录] [结果目录]")
    data_dir = isempty(args) ? joinpath(@__DIR__, "mnist") : abspath(args[1])
    result_dir = length(args) < 2 ? joinpath(@__DIR__, "bp_results") : abspath(args[2])
    x_train, y_train = load_mnist(data_dir, "train")
    x_test, y_test = load_mnist(data_dir, "t10k")
    @printf("Julia %s | 训练集 %d | 测试集 %d\n", VERSION, length(y_train), length(y_test))
    mkpath(result_dir)
    open(joinpath(result_dir, "history.csv"), "w") do history
        println(history, "hidden_layers,epoch,online_train_loss")
        open(joinpath(result_dir, "summary.csv"), "w") do summary
            println(summary, "hidden_layers,architecture,parameters,train_loss,train_accuracy,",
                "test_loss,test_accuracy,test_correct,test_count")
            for sizes in MODEL_SIZES
                run_model(sizes, x_train, y_train, x_test, y_test, history, summary, result_dir)
            end
        end
    end
    println("结果目录：", result_dir)
    return nothing
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
