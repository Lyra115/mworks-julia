# Market Trend Analysis / 市场趋势分析

This project loads historical index closes from CSV, compares least-squares polynomial fits, reports RMSE and R², and visualizes residuals and a short extrapolation with TyPlot.

本项目从 CSV 读取指数历史收盘价，比较最小二乘多项式拟合，计算 RMSE 与 R²，并使用 TyPlot 展示残差和短期曲线外推。

The sample contains 22 sessions. The script scales session positions to a compact interval for numerical stability and contrasts degrees 1, 3, and 6. The extrapolation is a visualization exercise based on a short historical sample; it is not a reliable market forecast.

示例数据包含 22 个交易日，报告记录的数据来源为 Investing.com 上证综合指数历史行情。脚本将交易日序号缩放到较小区间以改善数值稳定性，并比较 1、3、6 次多项式。外推仅用于展示拟合方法，样本较短，不能视为可靠的市场预测；复用行情前应自行核验数据来源与准确性。

The sample contains 22 sessions; its accompanying report identifies the source as Investing.com historical Shanghai Composite data. Session indices are scaled to improve numerical stability, and degrees 1, 3, and 6 are compared. The extrapolation only demonstrates the fitting method and is not a reliable market forecast; verify the source and values before reusing the data.

Run in MWORKS.Syslab with TyPlot available:

```sh
julia market-trend-analysis/market_trend_analysis.jl
```

需要在可用 TyPlot 的 MWORKS.Syslab 环境中运行。样例 CSV 仅包含日期和收盘价两列，可按相同格式替换。
