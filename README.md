# MWORKS Julia Projects

面向实际编程场景的 Julia 应用与数值工具，涵盖文本分析、矩阵处理、数据可视化、数值计算、交互式游戏和算法模拟。项目说明提供中英文双版，代码使用 Julia Base、标准库、Flux 及 Syslab 工具包。

A portfolio of Julia applications and numerical utilities for text analysis, matrix processing, data visualization, numerical computing, interactive games, and algorithmic simulations. Project guides are bilingual; code uses Julia Base, standard libraries, Flux and Syslab toolboxes.

## Projects / 项目

| Directory / 目录 | Application / 项目 | Focus / 技术重点 |
| --- | --- | --- |
| [numeric-types](numeric-types/) | Numeric operations / 数值运算 | Integer, floating-point, complex, and rational arithmetic / 整数、浮点、复数与有理数 |
| [text-analysis](text-analysis/) | Text analysis / 文本分析 | UTF-8 corpora, aliases, tokenization, and frequency counts / UTF-8 语料、别名、分词与词频 |
| [matrix-processing](matrix-processing/) | Matrix transformations / 矩阵变换 | Views, broadcasting, boundaries, and mutation / 视图、广播、边界与原地修改 |
| [number-guessing-game](number-guessing-game/) | Guessing game / 猜数游戏 | Input validation and session state / 输入校验与会话状态 |
| [card-dealing-simulator](card-dealing-simulator/) | Card dealing / 扑克牌发牌 | Fisher–Yates shuffle and set-based validation / Fisher–Yates 洗牌与集合校验 |
| [rock-paper-scissors](rock-paper-scissors/) | Random game simulation / 随机游戏模拟 | Outcome logic and reproducible simulations / 胜负判定与可复现模拟 |
| [prime-number-tool](prime-number-tool/) | Prime analysis / 素数分析 | Trial division bounded by √n / 截止至 √n 的试除法 |
| [narcissistic-numbers](narcissistic-numbers/) | Narcissistic numbers / 水仙花数 | Digit decomposition and aggregation / 数位分解与求和 |
| [descending-selection-sort](descending-selection-sort/) | Descending selection sort / 降序选择排序 | Selection sort and copy semantics / 选择排序与复制语义 |
| [expression-calculator](expression-calculator/) | Expression calculator / 表达式计算器 | Regex parsing and function dispatch / 正则解析与函数分派 |
| [minimum-distance-line-fit](minimum-distance-line-fit/) | Minimum-distance line fit / 最小垂直距离直线拟合 | Piecewise orientation search / 分段方向搜索 |
| [grayscale-image-analysis](grayscale-image-analysis/) | Grayscale image analysis / 灰度图像分析 | RGB conversion and eight-bin histogram / RGB 转灰度与八级直方图 |
| [market-trend-analysis](market-trend-analysis/) | Market trend analysis / 市场趋势分析 | Polynomial regression, residuals, and cautious extrapolation / 多项式拟合、残差与审慎外推 |
| [mnist-decision-tree](mnist-decision-tree/) | MNIST decision tree / MNIST 决策树分类 | Hand-crafted image features and CART / 自定义图像特征与 CART 分类 |
| [linear-regression](linear-regression/) | Linear regression / 线性回归 | Least squares / 最小二乘 |
| [principal-component-analysis](principal-component-analysis/) | Principal component analysis / 主成分分析 | Projection and reconstruction / 投影与重构 |
| [mnist-backpropagation](mnist-backpropagation/) | MNIST backpropagation / 反向传播网络 | Hidden layer depth / 隐藏层深度 |
| [mnist-cnn](mnist-cnn/) | MNIST CNN / 卷积神经网络 | Flux and dropout / 卷积与随机失活 |
| [production-planning](production-planning/) | Production planning / 多产品排产 | Dual bounds / 对偶上界 |
| [project-selection](project-selection/) | Project selection / 技改项目选择 | Binary programming / 0–1 规划 |
| [quadratic-optimization](quadratic-optimization/) | Quadratic optimization / 二次函数优化 | Gradient descent / 梯度下降 |
| [data](data/) | Text corpora / 文本语料 | Edition provenance and checksums / 版本来源与校验和 |
| [docs](docs/) | Technical notes / 技术说明 | Environment, algorithms, and validation / 环境、算法与验证 |

## Run / 运行

在仓库根目录运行各项目 README 中的命令。基础项目可使用 Julia 1.10；绘图项目需在提供 TyPlot 的 MWORKS.Syslab 环境中运行，不需另装绘图包。

Run the commands listed in each project README from the repository root. Core projects use Julia 1.10; plotting projects require MWORKS.Syslab, which provides TyPlot without a separate plotting-package installation.

## Verification / 验证

```sh
julia test/runtests.jl
```

测试覆盖数值处理、文本分析、矩阵边界、交互输入、牌堆与随机模拟，以及函数应用、图像像素处理和市场数据拟合。

The suite covers numeric processing, text analysis, matrix boundaries, interactive input, card and random simulations, function-focused applications, image-pixel processing, and market-data fitting.

