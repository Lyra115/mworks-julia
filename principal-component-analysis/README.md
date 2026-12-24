# Principal component analysis / 主成分分析

对每个特征减去均值，选取协方差矩阵最大特征值对应的方向。对 MNIST 保留十个主成分，可把 784 个像素映射为十个坐标。

Center each feature, then project onto the covariance eigenvectors with the largest eigenvalues. For MNIST, keeping ten directions maps 784 pixels to ten coordinates.

$$S=X_c^\top X_c/(n-1),\quad Z=X_c W,\quad \hat X=ZW^\top+\mathbf{1}\mu^\top$$

每行代表一个样本。以 (1,1)、(2,2)、(3,2)、(2,3) 为例，均值是 (2,2)。仅保留沿 (1,1) 的方向，后两个点都重构为 (2.5,2.5)，总平方误差为 1。

Rows represent samples. The four points above have mean (2,2). Projection onto the diagonal preserves the first two points and maps the last two to (2.5,2.5). The squared errors sum to 1, equal to three times the discarded eigenvalue of 1/3.
