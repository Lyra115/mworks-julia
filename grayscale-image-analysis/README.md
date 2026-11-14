# Grayscale Image Analysis / 灰度图像分析

This Julia utility reads an interleaved RGB byte image, converts pixels to 8-bit grayscale with luminance weights, and summarizes the result in eight intensity ranges. It displays a labeled histogram and a pie chart using TyPlot.

该 Julia 工具读取按 RGB 通道交错存储的原始图像字节，按亮度权重转换为 8 位灰度，并统计八个灰度区间的像素数量。程序使用 TyPlot 展示带标签的直方图和占比饼图。

The sample image is 1206 × 787 pixels. The script validates the byte count before reshaping and checks that the eight bins account for every pixel. Place the image beside the script or update `IMAGE_PATH`.

示例图像尺寸为 1206 × 787。脚本会在重排数据前检查字节数，并核对八个区间的总数是否等于像素总数。可将图像放在脚本旁，或修改 `IMAGE_PATH`。

Run in MWORKS.Syslab with TyPlot available:

```sh
julia grayscale-image-analysis/grayscale_image_analysis.jl
```

需要在可用 TyPlot 的 MWORKS.Syslab 环境中运行。
