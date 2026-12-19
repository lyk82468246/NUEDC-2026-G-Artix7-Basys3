# 周期信号测量分析装置设计报告

在本目录使用 XeLaTeX 连续编译两次。

```powershell
xelatex --disable-installer -interaction=nonstopmode -halt-on-error main.tex
xelatex --disable-installer -interaction=nonstopmode -halt-on-error main.tex
```

上述命令适用于 MiKTeX。源稿使用 SimSun、Microsoft YaHei 和 Times New Roman。插图位于 figures/。

重绘的图 1、图 3、图 4 源码（TikZ）位于 `figures/src/`，派生矢量预览图（文字转曲线 SVG）位于 `figures/svg/`。修改源码后可运行以下命令重新生成对应 PDF（供 `main.tex` 编译引用）与 SVG：

```powershell
pwsh -NoProfile -File figures/src/build_figures.ps1
```
