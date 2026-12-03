#Requires -Version 7.5
<#
.SYNOPSIS
Copia hw.nfe.dx.dll do diretório configurado de build para o destino de publicação.
#>
[CmdletBinding(SupportsShouldProcess)]
param([string] $ProjectRoot, [string] $ConfigPath, [string] $Destination)

$ErrorActionPreference = 'Stop'
try {
    Import-Module (Join-Path $PSScriptRoot '..\core\Build.Automation.psm1') -Force
    $context = New-HwBuildContext -ProjectRoot $ProjectRoot
    $outputDirectory = $context.BplRoot
    if (-not $ConfigPath) { $ConfigPath = Join-Path $context.ConfigRoot 'build.local.psd1' }
    if (Test-Path -LiteralPath $ConfigPath -PathType Leaf) {
        $settings = Import-PowerShellDataFile -LiteralPath $ConfigPath
        if ($settings.OutputDirectory) {
            $outputDirectory = [IO.Path]::GetFullPath($settings.OutputDirectory, $context.ProjectRoot)
        }
    }
    elseif ($PSBoundParameters.ContainsKey('ConfigPath')) {
        throw "Configuração de build não encontrada: $ConfigPath"
    }

    $source = Join-Path $outputDirectory 'hw.nfe.dx.dll'
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) {
        throw "DLL não encontrada em $source. Compile hw.nfe.dx.dll primeiro."
    }
    if (-not $Destination) { $Destination = Get-HwDefaultDeployDestination -Context $context }
    if (-not [IO.Path]::IsPathFullyQualified($Destination)) {
        throw 'Informe um destino absoluto ou um caminho de rede UNC.'
    }

    $target = Join-Path $Destination 'hw.nfe.dx.dll'
    if (-not $PSCmdlet.ShouldProcess($target, 'Publicar a DLL do ACBr DFe')) { exit 0 }
    if (Test-Path -LiteralPath $target -PathType Container) {
        throw "O caminho de destino da DLL é um diretório: $target"
    }
    Write-Host "Origem: $source"
    Write-Host "Destino: $target"
    [void][IO.Directory]::CreateDirectory($Destination)
    Copy-Item -LiteralPath $source -Destination $target -Force
    Write-Host 'Publicação da DLL do ACBr DFe concluída.'
    exit 0
}
catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
