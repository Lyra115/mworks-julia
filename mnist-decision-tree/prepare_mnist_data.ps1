# MNIST 数据集一键下载与解压
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$root = Split-Path -Parent $MyInvocation.MyCommand.Path

function Get-UInt32BE([string]$Path) {
    $stream = [System.IO.File]::OpenRead($Path)
    try {
        $b = New-Object byte[] 4
        if ($stream.Read($b, 0, 4) -ne 4) { throw "文件头不完整：$Path" }
        return [uint32]($b[0] * 16777216 + $b[1] * 65536 + $b[2] * 256 + $b[3])
    } finally {
        $stream.Dispose()
    }
}

function Test-IdxFile($Item, [string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    $info = Get-Item -LiteralPath $Path
    if ($info.Length -ne $Item.Length) { return $false }
    if ((Get-UInt32BE $Path) -ne $Item.Magic) { return $false }
    return $true
}

function Expand-Gzip([string]$GzipPath, [string]$OutputPath) {
    $inputStream = [System.IO.File]::OpenRead($GzipPath)
    try {
        $gzipStream = [System.IO.Compression.GzipStream]::new(
            $inputStream, [System.IO.Compression.CompressionMode]::Decompress
        )
        try {
            $outputStream = [System.IO.File]::Create($OutputPath)
            try { $gzipStream.CopyTo($outputStream) }
            finally { $outputStream.Dispose() }
        } finally {
            $gzipStream.Dispose()
        }
    } finally {
        $inputStream.Dispose()
    }
}

$items = @(
    @{
        Gz = "train-images-idx3-ubyte.gz"; File = "train-images-idx3-ubyte"
        Urls = @(
            "https://storage.googleapis.com/cvdf-datasets/mnist/train-images-idx3-ubyte.gz",
            "https://zenodo.org/records/10058130/files/train-images-idx3-ubyte.gz?download=1"
        )
        Magic = 2051; Length = 47040016
    },
    @{
        Gz = "train-labels-idx1-ubyte.gz"; File = "train-labels-idx1-ubyte"
        Urls = @(
            "https://storage.googleapis.com/cvdf-datasets/mnist/train-labels-idx1-ubyte.gz",
            "https://zenodo.org/records/10058130/files/train-labels-idx1-ubyte.gz?download=1"
        )
        Magic = 2049; Length = 60008
    },
    @{
        Gz = "t10k-images-idx3-ubyte.gz"; File = "t10k-images-idx3-ubyte"
        Urls = @(
            "https://storage.googleapis.com/cvdf-datasets/mnist/t10k-images-idx3-ubyte.gz",
            "https://zenodo.org/records/10058130/files/t10k-images-idx3-ubyte.gz?download=1"
        )
        Magic = 2051; Length = 7840016
    },
    @{
        Gz = "t10k-labels-idx1-ubyte.gz"; File = "t10k-labels-idx1-ubyte"
        Urls = @(
            "https://storage.googleapis.com/cvdf-datasets/mnist/t10k-labels-idx1-ubyte.gz",
            "https://zenodo.org/records/10058130/files/t10k-labels-idx1-ubyte.gz?download=1"
        )
        Magic = 2049; Length = 10008
    }
)

Write-Host ""
Write-Host "===== MNIST 数据准备开始 =====" -ForegroundColor Cyan
Write-Host "保存位置：$root"
Write-Host "将准备 60000 张训练图像 + 10000 张测试图像。"
Write-Host ""

foreach ($item in $items) {
    $outPath = Join-Path $root $item.File
    $gzPath = Join-Path $root $item.Gz

    if (Test-IdxFile $item $outPath) {
        Write-Host "[已存在且验证通过] $($item.File)" -ForegroundColor Green
        continue
    }

    if (Test-Path -LiteralPath $outPath) {
        Remove-Item -LiteralPath $outPath -Force
    }

    if (-not (Test-Path -LiteralPath $gzPath)) {
        $downloaded = $false
        foreach ($url in $item.Urls) {
            try {
                Write-Host "正在下载：$($item.Gz)"
                Invoke-WebRequest -Uri $url -OutFile $gzPath -UseBasicParsing
                if ((Get-Item -LiteralPath $gzPath).Length -gt 100) {
                    $downloaded = $true
                    break
                }
            } catch {
                Write-Host "当前下载源未成功，尝试备用源..." -ForegroundColor Yellow
                if (Test-Path -LiteralPath $gzPath) { Remove-Item -LiteralPath $gzPath -Force }
            }
        }
        if (-not $downloaded) {
            throw "下载失败：$($item.Gz)。请检查网络后重新双击本脚本。"
        }
    }

    Write-Host "正在解压：$($item.Gz)"
    Expand-Gzip $gzPath $outPath

    if (-not (Test-IdxFile $item $outPath)) {
        Remove-Item -LiteralPath $outPath -Force -ErrorAction SilentlyContinue
        throw "文件校验失败：$($item.File)。请删除对应 .gz 文件后重新运行。"
    }
    Write-Host "[完成并验证通过] $($item.File)" -ForegroundColor Green
}

Write-Host ""
Write-Host "===== MNIST 数据准备完成 =====" -ForegroundColor Green
Write-Host "四个 IDX 文件已放在 Julia 程序同一文件夹中。"
Write-Host "现在可以打开 exp_mnist_tree_nopkg.jl，在 MWorks Syslab 中运行。"
Write-Host ""

