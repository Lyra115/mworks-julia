# MNIST CNN / 卷积神经网络

三组卷积与池化提取特征，全连接分类器使用 Dropout。已有的[逐轮记录](results/accuracy.csv)显示，第五轮测试准确率为 98.57%。

Three convolution and pooling stages feed a dense classifier with dropout. The [recorded run](results/accuracy.csv) reached 98.57% test accuracy after five epochs.

## Model and recorded evidence / 模型与结果

Three convolution and max-pooling stages (8 → 16 → 32 channels), a 64-unit hidden dense layer, dropout 0.25 and ten output classes. The default training code uses Adam (0.001), batches of 128 and a fixed random seed (2026).

三组卷积与最大池化（8 → 16 → 32 通道），64 单元全连接隐藏层、Dropout 0.25、10 类输出。默认使用 Adam（0.001）、批量大小 128、固定随机种子 2026。

| Epoch / 轮次 | Train accuracy / 训练准确率 | Test accuracy / 测试准确率 |
| --- | ---: | ---: |
| 1 | 95.91% | 95.97% |
| 2 | 97.28% | 97.42% |
| 3 | 98.03% | 97.90% |
| 4 | 98.27% | 98.34% |
| 5 | 98.57% | 98.57% |

Source / 原始记录：[accuracy.csv](results/accuracy.csv). These are existing experiment metrics; training was not rerun for this document update. / 为既有实验结果，非本次文档更新重新训练得到。

## Run / 运行

用[数据准备脚本](../mnist-decision-tree/prepare_mnist_data.ps1)获取四个解压后的 IDX 文件，复制到本目录下的 `mnist/`。采用原始的 60,000 张训练图和 10,000 张测试图。

Run the linked preparation script and copy the four uncompressed IDX files from its directory into `mnist/` here. Both networks use the original 60,000/10,000 split.

在 Syslab 中使用 Julia 1.10 和 Flux 0.14 运行下方脚本。也可设置 `MNIST_DIR` 指向数据目录。

Use Julia 1.10 with Flux 0.14 in Syslab. Set `MNIST_DIR` to reuse an existing data directory.

```sh
julia train_cnn.jl
```
