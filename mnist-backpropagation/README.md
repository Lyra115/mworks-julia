# MNIST backpropagation / 反向传播网络

使用 Julia 标准库实现反向传播，比较单隐藏层和三隐藏层网络。训练 20 轮，将逐轮指标、汇总和混淆矩阵保存到 bp_results/。

Compare one and three hidden layers over 20 epochs using Julia standard libraries. The run writes learning curves as CSV data, summaries and confusion matrices to bp_results/.

## Run / 运行

用[数据准备脚本](../mnist-decision-tree/prepare_mnist_data.ps1)获取四个解压后的 IDX 文件，复制到本目录下的 `mnist/`。采用原始的 60,000 张训练图和 10,000 张测试图。

Run the linked preparation script and copy the four uncompressed IDX files from its directory into `mnist/` here. Both networks use the original 60,000/10,000 split.

```sh
julia bp_mnist.jl
```
