# Rebuild clean vector PDF figures (for XeLaTeX) and SVG exports (for preview/reuse).
# Usage: pwsh -File build_figures.ps1
$ErrorActionPreference = 'Stop'

$SrcDir = $PSScriptRoot
$FigDir = Split-Path -Parent $SrcDir
$SvgDir = Join-Path $FigDir 'svg'
New-Item -ItemType Directory -Force -Path $SvgDir | Out-Null

$Names = @(
    'system_block_clean',
    'hardware_connection_clean',
    'frame_transaction_clean'
)

$HasDvisvgm = $null -ne (Get-Command 'dvisvgm' -ErrorAction SilentlyContinue)
$HasPdftocairo = $null -ne (Get-Command 'pdftocairo' -ErrorAction SilentlyContinue)

Push-Location $SrcDir
try {
    foreach ($Name in $Names) {
        $Tex = "$Name.tex"
        $PdfLocal = "$Name.pdf"
        $PdfOut = Join-Path $FigDir "$Name.pdf"
        $SvgOut = Join-Path $SvgDir "$Name.svg"

        Write-Host "[1/2] Compiling $Tex -> $PdfOut"
        xelatex --disable-installer -interaction=nonstopmode -halt-on-error $Tex | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "xelatex failed for $Tex (exit code $LASTEXITCODE)"
        }
        Move-Item -Force $PdfLocal $PdfOut

        Write-Host "[2/2] Exporting $PdfOut -> $SvgOut"
        $SvgOk = $false
        if ($HasDvisvgm) {
            dvisvgm --pdf --no-fonts -o $SvgOut $PdfOut 2>&1 | Out-Host
            if ($LASTEXITCODE -eq 0 -and (Test-Path $SvgOut)) {
                $SvgOk = $true
            }
        }
        if (-not $SvgOk -and $HasPdftocairo) {
            Write-Host "  (falling back to pdftocairo -svg)"
            pdftocairo -svg $PdfOut $SvgOut
            if ($LASTEXITCODE -eq 0 -and (Test-Path $SvgOut)) {
                $SvgOk = $true
            }
        }
        if (-not $SvgOk) {
            throw "SVG export failed for $PdfOut (need dvisvgm with Ghostscript or pdftocairo)"
        }

        Remove-Item -Force "$Name.aux", "$Name.log" -ErrorAction SilentlyContinue
    }
    Write-Host "Done. PDFs in $FigDir and SVGs in $SvgDir."
}
finally {
    Pop-Location
}
