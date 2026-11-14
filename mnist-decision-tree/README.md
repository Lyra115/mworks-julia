# MNIST Decision Tree / MNIST 决策树分类

This Julia project classifies handwritten digits from the 70,000-image MNIST dataset. It builds 54 interpretable image features and trains a decision tree implemented in Julia, without a third-party machine-learning package.

本 Julia 项目使用 MNIST 的 70,000 张手写数字图像进行分类。程序提取 54 项可解释图像特征，并用 Julia 实现决策树，不依赖第三方机器学习包。

## Method / 方法

Each 28 × 28 image is represented by 49 block-average intensities from a 7 × 7 grid, plus ink density, two centroid coordinates, and horizontal and vertical symmetry scores. The CART tree uses Gini impurity and quantile-based candidate thresholds. A seeded 70:30 split makes the run repeatable; maximum-depth comparisons help illustrate model capacity and generalization.

每张 28 × 28 图像被表示为 7 × 7 网格的 49 个分块平均灰度，以及墨量、两个重心坐标和横纵对称度。CART 决策树使用基尼不纯度，并以分位数生成候选阈值。程序按固定随机种子将数据划分为 70% 训练集和 30% 测试集，并比较不同最大深度下的模型表现。

## Setup and run / 准备与运行

In PowerShell, download and validate the four MNIST IDX files:

```powershell
powershell -ExecutionPolicy Bypass -File .\mnist-decision-tree\prepare_mnist_data.ps1
```

在 PowerShell 中运行以上命令，下载并校验四个 MNIST IDX 文件。数据准备脚本会把数据保存到项目目录。

Open `mnist-decision-tree/mnist_decision_tree.jl` in MWORKS.Syslab and run it. The program uses TyPlot, available in the Syslab environment, and generates three figures: depth comparison, per-digit recall, and a truncated tree diagram.

在 MWORKS.Syslab 中打开并运行 `mnist-decision-tree/mnist_decision_tree.jl`。程序使用 Syslab 环境提供的 TyPlot，并生成三张图：深度对比、各数字召回率和截断层数后的决策树结构图。

## Recorded results / 运行结果

In the recorded run, the depth-unrestricted comparison reached 87.18% test accuracy. The selected final model uses maximum depth 10 and a minimum leaf size of 5, reaching 85.48% training accuracy and 83.00% test accuracy. These are distinct configurations and should not be conflated. The final model also reports a 10 × 10 confusion matrix and recall for each digit.

记录的一次运行中，深度不限的对比模型测试准确率为 87.18%；最终模型采用最大深度 10、叶节点最少 5 个样本，训练准确率为 85.48%，测试准确率为 83.00%。这是两种不同配置的结果，不能混用。最终模型还输出 10 × 10 混淆矩阵及各数字召回率。

The MNIST source images are downloaded when preparing the project and are not stored in this repository. Metrics depend on the input dataset and configured seed. This compact hand-crafted feature set and custom tree are intended as a transparent classification example, not as a benchmark against optimized vision models.

MNIST 图像在准备项目时下载，不随仓库保存。指标会受数据和随机种子配置影响。该项目用于展示可解释的特征设计和决策树实现，不代表与优化后的视觉模型进行性能比较。

