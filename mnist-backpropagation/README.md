# MNIST backpropagation / 反向传播网络

使用 Julia 标准库实现反向传播，比较单隐藏层和三隐藏层网络。训练 20 轮，将逐轮指标、汇总和混淆矩阵保存到 bp_results/。

Compare one and three hidden layers over 20 epochs using Julia standard libraries. The run writes learning curves as CSV data, summaries and confusion matrices to bp_results/.

## Experiment design / 实验设计

| Setting / 配置 | Value / 数值 |
| --- | --- |
| Shallow architecture / 浅层网络 | 784 → 128 → 10 |
| Deep architecture / 深层网络 | 784 → 128 → 64 → 32 → 10 |
| Training / 训练 | 20 epochs; mini-batch 256; seed 42 |
| Activation and loss / 激活与损失 | Sigmoid; numerically shifted log-softmax; cross-entropy |
| Outputs / 输出 | Training loss CSV, summary and per-model confusion matrices |

The implementation uses its own forward pass, gradient propagation and weight updates; no third-party ML package. The repository does not include a recorded accuracy table for this BP run, so no numerical result is claimed here.

使用自实现的前向传播、反向梯度和权重更新，不依赖第三方机器学习库。当前仓库未保存 BP 实验的准确率结果表，因此此处不声称未经记录的准确率。

## Run / 运行

用[数据准备脚本](../mnist-decision-tree/prepare_mnist_data.ps1)获取四个解压后的 IDX 文件，复制到本目录下的 `mnist/`。采用原始的 60,000 张训练图和 10,000 张测试图。

Run the linked preparation script and copy the four uncompressed IDX files from its directory into `mnist/` here. Both networks use the original 60,000/10,000 split.

```sh
julia bp_mnist.jl
```
