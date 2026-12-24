# Linear regression / 线性回归

对残差平方和分别求偏导。截距的一阶条件说明直线通过样本中心，代回斜率方程可得下式。

Minimize the sum of squared residuals. Differentiating with respect to the intercept gives the first identity below. Substitute it into the slope equation to obtain the second.

$$b=\bar y-w\bar x,\qquad w=\frac{\sum_i(x_i-\bar x)(y_i-\bar y)}{\sum_i(x_i-\bar x)^2}$$

若所有输入相同，斜率无法唯一确定。多元情形将常数列并入设计矩阵，令梯度为零得到 $X^\top X\beta=X^\top y$。满列秩时解唯一，实际计算可直接用 Julia 的左除运算。

A constant input leaves the slope unidentified. With an intercept column in the design matrix, setting the gradient to zero gives the normal equations above. Full column rank ensures uniqueness. In Julia, solve the least squares problem directly with `X \ y`.
