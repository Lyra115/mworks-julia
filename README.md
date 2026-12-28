# Julia & MWORKS Projects | 数值计算与机器学习作品集

A collection of Julia coursework and experiments in machine learning, image and text analysis, numerical optimization, algorithms and interactive programming. Source implementations, bilingual guides, recorded metrics and reproducible entry points are organized by topic.

面向机器学习、图像与文本处理、数值优化和算法实践的 Julia 课程作品集，包含源代码、中英文项目说明、实验结果记录和运行入口。

## Selected projects / 推荐重点项目

| Project / 项目 | Engineering evidence / 可展示成果 |
| --- | --- |
| [MNIST Decision Tree](mnist-decision-tree/) | 70,000 张图像、54 项人工特征、自实现 CART，深度对比及混淆矩阵；记录的深度不限模型测试准确率 **87.18%**，所选限制深度模型为 **83.00%**。 / Hand-crafted features, custom CART and depth analysis; recorded test accuracies of 87.18% (unrestricted) and 83.00% (selected depth-limited model). |
| [MNIST CNN](mnist-cnn/) | Flux 三组卷积池化、Dropout、逐轮评估；[一次已记录实验](mnist-cnn/results/accuracy.csv)第 5 轮测试准确率 **98.57%**。 / Three convolution/pooling stages, dropout and a recorded epoch-by-epoch evaluation. |
| [MNIST Backpropagation](mnist-backpropagation/) | Julia 标准库实现前向传播、Softmax、交叉熵和批量反向传播，比较 1 与 3 隐藏层。 / Manual forward/backpropagation in Julia with a shallow/deep architecture comparison. |
| [Grayscale Image Analysis](grayscale-image-analysis/) | RGB 转灰度及 8 档直方图；历史验证记录处理 **949,122** 个示例像素并核对计数。 / Grayscale conversion and eight-bin histogram with a recorded pixel-count check. |
| [Project Selection](project-selection/) · [Production Planning](production-planning/) | 0–1 整数规划、256 种组合枚举交叉验证，以及线性规划对偶上界核对。 / Binary optimization cross-checked by exhaustive enumeration and LP results checked against a dual bound. |

The decision tree uses a seeded 49,000/21,000 train/test split; CNN and BP use the original 60,000/10,000 split. The above recorded accuracies are experiment-specific, not a controlled model-to-model comparison or a claim of new benchmark results.

决策树采用固定种子的 49,000/21,000 划分；CNN 和 BP 使用原始 60,000/10,000 划分。上述准确率是各实验的历史记录，不能直接作为同一条件下的模型性能对比。

## Full project index / 完整项目索引

### Machine learning & mathematical foundations / 机器学习与数学基础

| Directory / 目录 | Project / 项目 | Technical focus / 技术重点 |
| --- | --- | --- |
| [mnist-decision-tree](mnist-decision-tree/) | MNIST decision tree / MNIST 决策树分类 | Hand-crafted image features and CART / 自定义图像特征与 CART 分类 |
| [mnist-backpropagation](mnist-backpropagation/) | MNIST backpropagation / 反向传播网络 | Hidden layer depth / 隐藏层深度 |
| [mnist-cnn](mnist-cnn/) | MNIST CNN / 卷积神经网络 | Flux and dropout / 卷积与随机失活 |
| [linear-regression](linear-regression/) | Linear regression / 线性回归 | Least squares / 最小二乘 |
| [principal-component-analysis](principal-component-analysis/) | Principal component analysis / 主成分分析 | Projection and reconstruction / 投影与重构 |

\* Linear regression and PCA are mathematical notes/examples, not standalone executable implementations in this repository. / 线性回归与 PCA 为原理推导和示例文档，当前目录没有独立可执行脚本。

### Data & media analysis / 数据与媒体分析

| Directory / 目录 | Project / 项目 | Technical focus / 技术重点 |
| --- | --- | --- |
| [text-analysis](text-analysis/) | Text analysis / 文本分析 | UTF-8 corpora, aliases, tokenization, and frequency counts / UTF-8 语料、别名、分词与词频 |
| [grayscale-image-analysis](grayscale-image-analysis/) | Grayscale image analysis / 灰度图像分析 | RGB conversion and eight-bin histogram / RGB 转灰度与八级直方图 |
| [market-trend-analysis](market-trend-analysis/) | Market trend analysis / 市场趋势分析 | Polynomial regression, residuals, and cautious extrapolation / 多项式拟合、残差与审慎外推 |
| [matrix-processing](matrix-processing/) | Matrix transformations / 矩阵变换 | Views, broadcasting, boundaries, and mutation / 视图、广播、边界与原地修改 |
| [minimum-distance-line-fit](minimum-distance-line-fit/) | Minimum-distance line fit / 最小垂直距离直线拟合 | Piecewise orientation search / 分段方向搜索 |

### Optimization / 最优化

| Directory / 目录 | Project / 项目 | Technical focus / 技术重点 |
| --- | --- | --- |
| [production-planning](production-planning/) | Production planning / 多产品排产 | Dual bounds / 对偶上界 |
| [project-selection](project-selection/) | Project selection / 技改项目选择 | Binary programming / 0–1 规划 |
| [quadratic-optimization](quadratic-optimization/) | Quadratic optimization / 二次函数优化 | Gradient descent / 梯度下降 |

### Algorithms & programming practice / 算法与编程实践

| Directory / 目录 | Project / 项目 | Technical focus / 技术重点 |
| --- | --- | --- |
| [numeric-types](numeric-types/) | Numeric operations / 数值运算 | Integer, floating-point, complex, and rational arithmetic / 整数、浮点、复数与有理数 |
| [number-guessing-game](number-guessing-game/) | Guessing game / 猜数游戏 | Input validation and session state / 输入校验与会话状态 |
| [card-dealing-simulator](card-dealing-simulator/) | Card dealing / 扑克牌发牌 | Fisher–Yates shuffle and set-based validation / Fisher–Yates 洗牌与集合校验 |
| [rock-paper-scissors](rock-paper-scissors/) | Random game simulation / 随机游戏模拟 | Outcome logic and reproducible simulations / 胜负判定与可复现模拟 |
| [prime-number-tool](prime-number-tool/) | Prime analysis / 素数分析 | Trial division bounded by √n / 截止至 √n 的试除法 |
| [narcissistic-numbers](narcissistic-numbers/) | Narcissistic numbers / 水仙花数 | Digit decomposition and aggregation / 数位分解与求和 |
| [descending-selection-sort](descending-selection-sort/) | Descending selection sort / 降序选择排序 | Selection sort and copy semantics / 选择排序与复制语义 |
| [expression-calculator](expression-calculator/) | Expression calculator / 表达式计算器 | Regex parsing and function dispatch / 正则解析与函数分派 |

### Resources / 资源

| Directory / 目录 | Project / 项目 | Technical focus / 技术重点 |
| --- | --- | --- |
| [data](data/) | Text corpora / 文本语料 | Edition provenance and checksums / 版本来源与校验和 |
| [docs](docs/) | Technical notes / 技术说明 | Environment, algorithms, and validation / 环境、算法与验证 |


## Run and verify / 运行与验证

```sh
git clone https://github.com/Lyra115/mworks-julia.git
cd mworks-julia
julia test/runtests.jl
```

- 核心项目使用 Julia 1.10 与标准库；绘图需要 MWORKS.Syslab / TyPlot，优化项目需要 TyOptimization / TyMath，CNN 需要 Flux 0.14。 / Core projects use Julia 1.10 and standard libraries; plot, optimization and CNN projects require their documented toolboxes or packages.
- MNIST 图像不包含于仓库，按项目说明准备 IDX 数据。 / MNIST images are not bundled; prepare the IDX data using the project instructions.
- 历史验证记录：15 组测试、102 项断言全部通过（见 [validation notes](docs/validation.md)）；范围为对应基础项目，不包含所有模型训练和优化脚本。 / Recorded validation: 102 passing assertions across 15 test sets; this does not cover all training or optimization scripts.
- [Environment / 环境](docs/environment.md) · [Implementation / 技术说明](docs/implementation.md) · [Example output / 输出样例](docs/example-output.md)

## Related portfolio / 相关作品

[Java Projects Portfolio](https://github.com/Lyra115/Java-learning) — Java data structures, scheduling, console, Swing and Android applications.

These projects are educational experiments and prototypes, not production services. / 这些是课程实践与实验原型，并非企业生产服务。
