# ============================================================
# MNIST handwritten digit classification with a custom decision tree
#   - 数据：MNIST（70000 张 28×28 手写数字），按 7:3 随机划分训练集 / 测试集
#   - Features: 7×7 block intensity, ink density, centroid, and symmetry (54 total)
#   - Model: custom CART classifier with Gini impurity, confusion matrix, and tree visualization
#   - 不需要安装 DecisionTree 等额外的包
# 数据文件放在本程序同一个文件夹里，支持两种常见格式：
#   ① idx 格式（解压后的 4 个文件）：train-images-idx3-ubyte、train-labels-idx1-ubyte、
#                                    t10k-images-idx3-ubyte、t10k-labels-idx1-ubyte
#   ② csv 格式：mnist_train.csv、mnist_test.csv（每行：标签 + 784 个像素）
# ============================================================
using Random, Statistics, Printf, DelimitedFiles
using TyPlot

# ---------- 可以修改的设置 ----------
const TRAIN_RATIO = 0.7                 # 七成训练、三成测试
const N_USE = 70000                     # 使用多少张图像（想快速试跑可改成 10000）
const SEED = 2026                       # 随机种子：保证每次划分结果相同
const FINAL_DEPTH = 10                  # 最终模型的最大深度
const MIN_LEAF = 5                      # 叶子节点最少样本数
const MIN_SPLIT = 10                    # 内部节点再划分所需最少样本数
const DEPTH_LIST = [3, 5, 8, 12, -1]    # 对比实验用的最大深度（-1 表示不限制）
const DRAW_DEPTH = 3                    # 决策树图只画前几层
const NBINS = 32                        # 每个特征最多分成 32 个箱（候选阈值最多 31 个）

# ============================================================
# 1. 读取 MNIST 数据
# ============================================================
const TRAIN_IMAGES = ["train-images-idx3-ubyte", "train-images.idx3-ubyte"]
const TRAIN_LABELS = ["train-labels-idx1-ubyte", "train-labels.idx1-ubyte"]
const TEST_IMAGES = ["t10k-images-idx3-ubyte", "t10k-images.idx3-ubyte"]
const TEST_LABELS = ["t10k-labels-idx1-ubyte", "t10k-labels.idx1-ubyte"]
const CSV_FILES = ["mnist_train.csv", "mnist_test.csv"]

"在候选文件名里找出存在的那一个，都不存在则返回 nothing"
function find_file(names)
    i = findfirst(name -> isfile(joinpath(@__DIR__, name)), names)
    return i === nothing ? nothing : joinpath(@__DIR__, names[i])
end

"读取 idx 格式的图像文件，返回 28×28×N 的数组：img[x, y, k]，x 是列、y 是行"
function read_idx_images(path)
    open(path, "r") do io
        magic = ntoh(read(io, UInt32))               # 文件头（大端存储），图像文件应为 2051
        magic == 2051 || error("不是 idx 图像文件：", path)
        n = Int(ntoh(read(io, UInt32)))
        rows = Int(ntoh(read(io, UInt32)))
        cols = Int(ntoh(read(io, UInt32)))
        data = read(io, n * rows * cols)             # 所有像素（0~255），按行存放
        return reshape(data, cols, rows, n)
    end
end

"读取 idx 格式的标签文件，返回整数标签（0~9）"
function read_idx_labels(path)
    open(path, "r") do io
        magic = ntoh(read(io, UInt32))               # 标签文件应为 2049
        magic == 2049 || error("不是 idx 标签文件：", path)
        n = Int(ntoh(read(io, UInt32)))
        return Int.(read(io, n))
    end
end

"读取 csv 格式：每行第 1 列是标签，后 784 列是像素（可以有表头）"
function load_csv(path)
    data = readdlm(path, ',')
    if !(data[1, 1] isa Number)                      # 第一行是表头，去掉
        data = data[2:end, :]
    end
    data = Int.(data)
    labels = data[:, 1]
    images = reshape(UInt8.(data[:, 2:end])', 28, 28, size(data, 1))
    return images, labels
end

"读取全部 MNIST 数据（训练集 + 测试集合并），找不到文件时返回 nothing"
function load_mnist()
    ti, tl = find_file(TRAIN_IMAGES), find_file(TRAIN_LABELS)
    if ti !== nothing && tl !== nothing
        imgs = [read_idx_images(ti)]
        labs = [read_idx_labels(tl)]
        ei, el = find_file(TEST_IMAGES), find_file(TEST_LABELS)
        if ei !== nothing && el !== nothing
            push!(imgs, read_idx_images(ei))
            push!(labs, read_idx_labels(el))
        end
        println("  数据来源：idx 文件")
        return cat(imgs...; dims = 3), vcat(labs...)
    end
    csvs = filter(name -> isfile(joinpath(@__DIR__, name)), CSV_FILES)
    if !isempty(csvs)
        csv_paths = joinpath.(@__DIR__, csvs)
        parts = [load_csv(f) for f in csv_paths]
        println("  数据来源：csv 文件 ", join(csvs, "、"))
        return cat([p[1] for p in parts]...; dims = 3), vcat([p[2] for p in parts]...)
    end
    return nothing
end

# ============================================================
# 2. 自己设计特征（共 54 个）
#    ① 7×7 分块：把 28×28 的图像分成 49 块（每块 4×4 像素），每块取平均灰度
#    ② 墨量：整幅图像的平均灰度（数字笔画越多越大，如 8 比 1 大）
#    ③ 重心 x、重心 y：笔画的“重心”位置（如 7 的重心偏上）
#    ④ 左右对称、上下对称：图像与其镜像的相似程度（如 0、8 对称性高）
# ============================================================
const NBLOCK = 7
const BLOCK_NAMES = ["B$(r)$(c)" for r in 1:NBLOCK for c in 1:NBLOCK]
const EXTRA_NAMES = ["墨量", "重心x", "重心y", "左右对称", "上下对称"]
const FEATURE_NAMES = vcat(BLOCK_NAMES, EXTRA_NAMES)
const NFEAT = length(FEATURE_NAMES)
const XS = collect(1:28)                 # 列坐标（沿第 1 维）
const YS = collect(1:28)'                # 行坐标（沿第 2 维）

"把一张图像（28×28，取值 0~1，img[x, y]）的 54 个特征写进 row"
function extract_features!(row, img)
    f = 1
    for r in 1:NBLOCK, c in 1:NBLOCK     # r 是行方向的块号，c 是列方向的块号
        ys = (4r-3):(4r)                 # 这一块覆盖的行
        xs = (4c-3):(4c)                 # 这一块覆盖的列
        row[f] = mean(view(img, xs, ys))
        f += 1
    end
    total = sum(img)
    row[f] = total / (28 * 28)           # 墨量
    f += 1
    if total > 0
        row[f] = sum(img .* XS) / total / 28        # 重心 x（0~1）
        row[f+1] = sum(img .* YS) / total / 28      # 重心 y（0~1）
    else
        row[f] = 0.5
        row[f+1] = 0.5
    end
    f += 2
    row[f] = 1 - mean(abs.(img .- reverse(img, dims = 1)))      # 左右对称
    row[f+1] = 1 - mean(abs.(img .- reverse(img, dims = 2)))    # 上下对称
    return row
end

"对全部图像提取特征，返回 N × 54 的特征矩阵"
function build_features(images)
    n = size(images, 3)
    F = zeros(n, NFEAT)
    for k in 1:n
        img = Float64.(view(images, :, :, k)) ./ 255
        extract_features!(view(F, k, :), img)
    end
    return F
end

# ============================================================
# 3. 按 7:3 划分训练集和测试集
# ============================================================
function split_data(F, labels; ratio = TRAIN_RATIO, seed = SEED)
    n = length(labels)
    idx = shuffle(MersenneTwister(seed), 1:n)        # 随机打乱
    n_train = round(Int, ratio * n)
    tr = idx[1:n_train]                              # 前 70% 训练
    te = idx[n_train+1:end]                          # 后 30% 测试
    return F[tr, :], labels[tr], F[te, :], labels[te]
end

# ============================================================
# 4. 自己实现的决策树（CART 分类树，用基尼不纯度选择分裂）
#    为了训练得快：先把每个特征按分位数分成最多 32 个箱，只在箱的边界处试探阈值
# ============================================================
abstract type TNode end

"叶子节点：majority 是预测的数字，counts 是落在这里的各数字（0~9）的训练样本数"
struct TLeaf <: TNode
    majority::Int
    counts::Vector{Int}
end

"内部节点：特征 featid 的值 < featval 走左边，否则走右边"
struct TSplit <: TNode
    featid::Int
    featval::Float64
    left::TNode
    right::TNode
end

"基尼不纯度：1 - Σ(各类占比的平方)，越小说明这一堆样本越“纯”"
function gini(counts, n)
    n == 0 && return 0.0
    s = 0.0
    for c in counts
        s += (c / n)^2
    end
    return 1 - s
end

"为每个特征计算候选阈值（分位数），返回每个特征的阈值数组"
function make_edges(X)
    qs = collect(1:NBINS-1) ./ NBINS
    return [unique(quantile(view(X, :, j), qs)) for j in 1:size(X, 2)]
end

"把每个特征值换成所在箱的编号（1 ~ 阈值个数+1）。编号 ≤ t 等价于 特征值 < edges[t]"
function bin_features(X, edges)
    n, m = size(X)
    B = zeros(UInt8, n, m)
    for j in 1:m
        e = edges[j]
        for i in 1:n
            B[i, j] = searchsortedlast(e, X[i, j]) + 1
        end
    end
    return B
end

"在样本 idx 上找最好的 (特征, 阈值)：使分裂后两边的加权基尼不纯度最小"
function best_split(B, y, edges, idx, total)
    n = length(idx)
    best_j, best_t, best_imp = 0, 0, Inf
    h = zeros(Int, NBINS + 1, 10)
    left = zeros(Int, 10)
    right = zeros(Int, 10)
    for j in 1:size(B, 2)
        nb = length(edges[j]) + 1
        nb < 2 && continue
        fill!(view(h, 1:nb, :), 0)
        for i in idx
            h[B[i, j], y[i] + 1] += 1                # 统计每个箱里各数字的个数
        end
        fill!(left, 0)
        nl = 0
        for t in 1:nb-1                              # 依次把前 t 个箱放到左边
            for k in 1:10
                left[k] += h[t, k]
                nl += h[t, k]
            end
            nr = n - nl
            (nl < MIN_LEAF || nr < MIN_LEAF) && continue
            for k in 1:10
                right[k] = total[k] - left[k]
            end
            imp = (nl * gini(left, nl) + nr * gini(right, nr)) / n
            if imp < best_imp
                best_j, best_t, best_imp = j, t, imp
            end
        end
    end
    return best_j, best_t, best_imp
end

"递归生长一棵树。max_depth = -1 表示不限制深度"
function grow(B, y, edges, idx, depth, max_depth)
    n = length(idx)
    cnt = zeros(Int, 10)
    for i in idx
        cnt[y[i] + 1] += 1
    end
    leaf = TLeaf(argmax(cnt) - 1, cnt)               # 先准备好叶子：预测样本最多的数字
    if (max_depth != -1 && depth >= max_depth) || n < MIN_SPLIT || maximum(cnt) == n
        return leaf                                  # 到达最大深度 / 样本太少 / 已经纯了
    end
    j, t, imp = best_split(B, y, edges, idx, cnt)
    if j == 0 || imp >= gini(cnt, n) - 1e-12
        return leaf                                  # 找不到能让不纯度下降的分裂
    end
    left_idx = Int[]
    right_idx = Int[]
    for i in idx
        if B[i, j] <= t
            push!(left_idx, i)
        else
            push!(right_idx, i)
        end
    end
    return TSplit(j, edges[j][t],
                  grow(B, y, edges, left_idx, depth + 1, max_depth),
                  grow(B, y, edges, right_idx, depth + 1, max_depth))
end

"训练决策树。bins 是 (edges, B)：事先算好的候选阈值和分箱后的特征"
function train_tree(bins, y, max_depth)
    return grow(bins.B, y, bins.edges, collect(1:length(y)), 0, max_depth)
end

"用决策树预测一行特征：从根出发，逐层判断，走到叶子"
function predict_one(node, x)
    while node isa TSplit
        node = x[node.featid] < node.featval ? node.left : node.right
    end
    return node.majority
end

predict_tree(node, X) = [predict_one(node, view(X, i, :)) for i in 1:size(X, 1)]
accuracy(model, X, y) = mean(predict_tree(model, X) .== y)

tree_depth(node) = node isa TLeaf ? 0 : 1 + max(tree_depth(node.left), tree_depth(node.right))
n_leaves(node) = node isa TLeaf ? 1 : n_leaves(node.left) + n_leaves(node.right)
subtree_counts(node) = node isa TLeaf ? node.counts : subtree_counts(node.left) .+ subtree_counts(node.right)
majority_label(node) = argmax(subtree_counts(node)) - 1

"改变最大深度，比较训练 / 测试准确率（观察欠拟合与过拟合），并画折线图"
function compare_depths(bins, Xtr, ytr, Xte, yte)
    println("  设定深度  实际深度    叶子数    训练准确率    测试准确率   耗时(秒)")
    tr_acc = Float64[]
    te_acc = Float64[]
    for d in DEPTH_LIST
        t0 = time()
        m = train_tree(bins, ytr, d)
        secs = time() - t0
        a_tr = accuracy(m, Xtr, ytr)
        a_te = accuracy(m, Xte, yte)
        push!(tr_acc, a_tr)
        push!(te_acc, a_te)
        @printf("  %6s  %8d  %8d  %10.2f%%  %10.2f%%  %8.1f\n",
                d == -1 ? "不限" : string(d), tree_depth(m), n_leaves(m),
                a_tr * 100, a_te * 100, secs)
    end

    figure()
    plot(1:length(DEPTH_LIST), tr_acc .* 100, "-o")
    hold("on")
    plot(1:length(DEPTH_LIST), te_acc .* 100, "-o")
    hold("off")
    xticks(collect(1:length(DEPTH_LIST)))
    xticklabels([d == -1 ? "不限" : string(d) for d in DEPTH_LIST])
    legend(["训练准确率", "测试准确率"])
    title("决策树最大深度与准确率")
    xlabel("最大深度")
    ylabel("准确率 (%)")
    grid("on")
end

"混淆矩阵：C[真实类别+1, 预测类别+1]"
function confusion(pred, truth)
    C = zeros(Int, 10, 10)
    for (p, t) in zip(pred, truth)
        C[t+1, p+1] += 1
    end
    return C
end

function show_confusion(C)
    println("  混淆矩阵（行：真实数字，列：预测数字）：")
    print("  真实\\预测")
    for j in 0:9
        @printf("%6d", j)
    end
    println()
    for i in 1:10
        @printf("  %8d  ", i - 1)
        for j in 1:10
            @printf("%6d", C[i, j])
        end
        println()
    end
end

"用文字输出决策树的前 max_depth 层"
function print_tree_text(node, max_depth, depth = 0)
    pad = "    " ^ depth
    if node isa TLeaf
        println(pad, "→ 数字 ", node.majority, "（样本数 ", sum(node.counts), "）")
    elseif depth >= max_depth
        println(pad, "→ …（多数类：数字 ", majority_label(node), "，样本数 ", sum(subtree_counts(node)), "）")
    else
        println(pad, FEATURE_NAMES[node.featid], " < ", round(node.featval, digits = 3), " ?")
        println(pad, "├─ 是：")
        print_tree_text(node.left, max_depth, depth + 1)
        println(pad, "└─ 否：")
        print_tree_text(node.right, max_depth, depth + 1)
    end
end

# ============================================================
# 5. 画出决策树模型图（前 DRAW_DEPTH 层）
# ============================================================
"截断到 d 层后子树有多少个叶子（用来排版）"
trunc_leaves(node, d) = (node isa TLeaf || d <= 0) ? 1 :
                        trunc_leaves(node.left, d - 1) + trunc_leaves(node.right, d - 1)

"递归画出一个节点，x 方向占 [lo, hi]，返回这个节点的横坐标"
function draw_tree_node(node, lo, hi, depth)
    x = (lo + hi) / 2
    y = -depth
    if node isa TLeaf
        text(x, y, "数字 $(node.majority)")
        return x
    elseif depth >= DRAW_DEPTH
        text(x, y, "…多数类 $(majority_label(node))")
        return x
    end
    text(x, y, "$(FEATURE_NAMES[node.featid]) < $(round(node.featval, digits = 2))")
    nl = trunc_leaves(node.left, DRAW_DEPTH - depth - 1)
    nr = trunc_leaves(node.right, DRAW_DEPTH - depth - 1)
    mid = lo + (hi - lo) * nl / (nl + nr)
    xl = draw_tree_node(node.left, lo, mid, depth + 1)
    xr = draw_tree_node(node.right, mid, hi, depth + 1)
    plot([x, xl], [y - 0.15, y - 0.85], "b")         # 左分支：特征值 < 阈值
    plot([x, xr], [y - 0.15, y - 0.85], "b")         # 右分支：特征值 ≥ 阈值
    return x
end

function draw_tree(model)
    figure()
    hold("on")
    draw_tree_node(model, 0.0, 1.0, 0)
    hold("off")
    xlim([-0.05, 1.05])
    ylim([-DRAW_DEPTH - 0.6, 0.4])
    title("决策树模型图（前 $(DRAW_DEPTH) 层；左分支：特征 < 阈值，右分支：特征 ≥ 阈值）")
end

# ============================================================
# 主程序
# ============================================================
function main()
    println("=" ^ 60)
    println("        MNIST handwritten digit classification")
    println("=" ^ 60)

    println("\n【1】读取数据")
    data = load_mnist()
    if data === nothing
        println("  找不到 MNIST 数据文件！请把 idx 或 csv 格式的数据放到本程序所在的文件夹。")
        return
    end
    images, labels = data
    total = length(labels)
    if N_USE < total                                  # 只用其中一部分（随机抽取）
        sub = shuffle(MersenneTwister(SEED), 1:total)[1:N_USE]
        images = images[:, :, sub]
        labels = labels[sub]
    end
    println("  共 ", length(labels), " 张图像，每张 ", size(images, 1), " × ", size(images, 2), " 像素")

    println("\n【2】提取特征（自己设计的 ", NFEAT, " 个特征）")
    t0 = time()
    F = build_features(images)
    @printf("  特征矩阵大小：%d × %d，耗时 %.1f 秒\n", size(F, 1), size(F, 2), time() - t0)

    println("\n【3】按 7:3 划分训练集和测试集")
    Xtr, ytr, Xte, yte = split_data(F, labels)
    println("  训练集：", length(ytr), " 张（", round(Int, TRAIN_RATIO * 100), "%），测试集：",
            length(yte), " 张（", 100 - round(Int, TRAIN_RATIO * 100), "%）")
    println("  训练集各数字数量（0~9）：", [count(==(d), ytr) for d in 0:9])

    println("\n【4】不同最大深度的对比（观察欠拟合与过拟合）")
    edges = make_edges(Xtr)                           # 候选阈值只用训练集计算
    bins = (edges = edges, B = bin_features(Xtr, edges))
    compare_depths(bins, Xtr, ytr, Xte, yte)

    println("\n【5】最终模型：最大深度 ", FINAL_DEPTH, "，叶子最少 ", MIN_LEAF, " 个样本")
    model = train_tree(bins, ytr, FINAL_DEPTH)
    println("  树的实际深度：", tree_depth(model), "，叶子数：", n_leaves(model))
    @printf("  训练集准确率：%.2f%%\n", accuracy(model, Xtr, ytr) * 100)
    pred = predict_tree(model, Xte)
    @printf("  测试集准确率：%.2f%%\n", mean(pred .== yte) * 100)

    C = confusion(pred, yte)
    show_confusion(C)
    recall = [C[k, k] / sum(C[k, :]) for k in 1:10]
    println("  各数字的识别率（召回率）：")
    for k in 1:10
        @printf("    数字 %d：%6.2f%%\n", k - 1, recall[k] * 100)
    end

    println("\n【6】决策树结构（文字版，前 ", DRAW_DEPTH, " 层）")
    print_tree_text(model, DRAW_DEPTH)

    figure()
    bar(0:9, recall .* 100)
    xticks(collect(0:9))
    title("各数字的识别率")
    xlabel("数字")
    ylabel("识别率 (%)")
    grid("on")

    draw_tree(model)
    println("\n已绘制：深度对比图、各数字识别率图、决策树模型图")
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end

