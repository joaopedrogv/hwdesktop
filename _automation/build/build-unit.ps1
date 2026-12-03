#Requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $UnitFile,
    [Parameter(Mandatory)] [ValidateSet('Delphi2006', 'Rio')] [string] $Compiler,
    [string] $ProjectFile,
    [ValidateSet('Debug', 'Release')] [string] $Configuration = 'Debug',
    [string] $DelphiBin,
    [string[]] $UnitPath = @(),
    [string[]] $IncludePath = @()
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false

function Resolve-SearchPaths {
    param([string[]] $Paths, [string] $Base)

    foreach ($path in $Paths) {
        if ($path) { [IO.Path]::GetFullPath($path.Trim('" ').Trim(), $Base) }
    }
}

function Get-BinarySearchPaths {
    param([string[]] $Paths, [string] $WorkDirectory)

    $index = 0
    foreach ($path in ($Paths | Where-Object { $_ -and [IO.Directory]::Exists($_) } | Select-Object -Unique)) {
        $dcus = [IO.Directory]::GetFiles($path, '*.dcu')
        if ($dcus.Count -eq 0) { continue }

        if ([IO.Directory]::GetFiles($path, '*.pas').Length -eq 0) {
            $path
            continue
        }

        $index++
        $binaryDirectory = [IO.Directory]::CreateDirectory((Join-Path $WorkDirectory "lib$index")).FullName
        foreach ($dcu in $dcus) {
            [IO.File]::Copy($dcu, (Join-Path $binaryDirectory ([IO.Path]::GetFileName($dcu))))
        }
        $binaryDirectory
    }
}

try {
    $root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).ProviderPath
    $unit = Get-Item -LiteralPath $UnitFile
    if ($unit.PSIsContainer -or $unit.Extension -ne '.pas' -or
        (Get-Content -LiteralPath $unit.FullName -Raw -Encoding Latin1) -notmatch '(?im)^\s*unit\s+[\w.]+\s*;') {
        throw 'Informe o arquivo .pas de uma unit Delphi.'
    }

    $project = if ($ProjectFile) { Get-Item -LiteralPath $ProjectFile }
    if ($Compiler -eq 'Rio' -and -not $project) {
        throw 'Informe o projeto .dproj em -ProjectFile para o Delphi Rio.'
    }
    if ($project -and $project.Extension -ne $(if ($Compiler -eq 'Rio') { '.dproj' } else { '.dpk' })) {
        throw "Projeto incompatível com $Compiler. Use .dproj no Rio ou .dpk no Delphi 2006."
    }

    $programFiles = [Environment]::GetEnvironmentVariable('ProgramFiles(x86)')
    $projectPaths = @()
    $projectIncludes = @()
    $projectResources = @()
    $packageDirectories = @()
    $compilerOptions = @()
    $definitions = @()
    if ($Compiler -eq 'Delphi2006') {
        $legacy = @{}
        $legacyConfig = Join-Path $root '_automation\config\config-paths.bat'
        if (Test-Path -LiteralPath $legacyConfig -PathType Leaf) {
            $previousConfig = $env:HW_UNIT_CONFIG
            try {
                $env:HW_UNIT_CONFIG = $legacyConfig
                $legacyPaths = & $env:ComSpec /d /v:off /c 'call "%HW_UNIT_CONFIG%" >nul && (set BORLAND_BASE & set RADAR_BASE & set FUNC_BASE & set UNIT_DIR & set INCLUDE_DIR) 2>nul'
            }
            finally { $env:HW_UNIT_CONFIG = $previousConfig }
            foreach ($line in $legacyPaths) {
                if ($line -match '^(BORLAND_BASE|RADAR_BASE|FUNC_BASE|UNIT_DIR|INCLUDE_DIR)=(.*)$') {
                    $legacy[$Matches[1]] = $Matches[2]
                }
            }
        }
        if (-not $DelphiBin) {
            $base = $legacy.BORLAND_BASE ?? (Join-Path $programFiles 'Borland\BDS\4.0')
            $DelphiBin = Join-Path $base 'bin'
        }
        $delphiRoot = Split-Path -Parent $DelphiBin
        $libraries = @(
            (Join-Path $delphiRoot 'lib')
            (Join-Path $delphiRoot 'lib\Obj')
            (Join-Path $delphiRoot 'lib\Indy10')
            (Join-Path $delphiRoot 'Imports')
            (Join-Path $delphiRoot 'Quickrep5')
            $legacy.RADAR_BASE
        )
        if ($legacy.FUNC_BASE -and (Test-Path -LiteralPath $legacy.FUNC_BASE -PathType Container)) {
            $libraries += @(Get-ChildItem -LiteralPath $legacy.FUNC_BASE -Filter '*.dcu' -Recurse -File |
                Select-Object -ExpandProperty DirectoryName -Unique)
        }
        $dcpDirectory = Join-Path $root 'dcp'
        $packageDirectories = @($dcpDirectory)
        $packages = foreach ($name in @('pkUtils', 'enterHw', 'QR5RunD2006')) {
            if ([IO.File]::Exists((Join-Path $dcpDirectory "$name.dcp")) -or
                [IO.File]::Exists((Join-Path $delphiRoot "lib\$name.dcp"))) {
                $name
            }
        }
        if ($packages) { $compilerOptions += "-LU$($packages -join ';')" }

        $output = Join-Path $root 'dcu'
        $base = if ($project) { $project.DirectoryName } else { $root }
        if ($project) {
            $cfg = Join-Path $base "$($project.BaseName).cfg"
            if (Test-Path -LiteralPath $cfg -PathType Leaf) {
                foreach ($line in (Get-Content -LiteralPath $cfg -Encoding Latin1)) {
                    if ($line -match '^-N0(.+)$') {
                        $output = Resolve-SearchPaths @($Matches[1]) $base
                    }
                    if ($line -match '^-([UIR])(.+)$') {
                        $flag = $Matches[1]
                        $paths = @(Resolve-SearchPaths ($Matches[2].Trim('"') -split ';') $base)
                        switch ($flag) {
                            'U' { $projectPaths += $paths }
                            'I' { $projectIncludes += $paths }
                            'R' { $projectResources += $paths }
                        }
                    }
                }
            }
        }
        $projectPaths += @(Resolve-SearchPaths ($legacy.UNIT_DIR -split ';') $base)
        $projectIncludes += @(Resolve-SearchPaths ($legacy.INCLUDE_DIR -split ';') $base)
        $outputSwitch = '-N0'
    }
    else {
        if (-not $DelphiBin) { $DelphiBin = Join-Path $programFiles 'Embarcadero\Studio\20.0\bin' }
        $delphiRoot = Split-Path -Parent $DelphiBin
        $libraries = @(
            (Join-Path $delphiRoot 'lib\win32\release')
            (Join-Path $delphiRoot 'lib\win32\release\EN')
            (Join-Path $delphiRoot 'Imports')
        )
        $namespaces = 'Winapi;System.Win;Data.Win;Datasnap.Win;Web.Win;Soap.Win;Xml.Win;Bde;System;Xml;Data;Datasnap;Web;Soap;Vcl;Vcl.Imaging;Vcl.Touch;Vcl.Samples;Vcl.Shell'
        [xml]$xml = Get-Content -LiteralPath $project.FullName -Raw
        $base = $project.DirectoryName
        $cfgKey = $xml.SelectSingleNode("//*[local-name()='BuildConfiguration' and @Include='$Configuration']/*[local-name()='Key']").InnerText
        $active = @('Base', 'Base_Win32', $cfgKey, ($cfgKey + '_Win32'))
        $values = @{ Platform = 'Win32'; Config = $Configuration; BDS = $delphiRoot }
        if ($project.Name -eq 'hw.nfe.dx.dproj') {
            $config = Get-Item -LiteralPath (Join-Path $root '_automation\config\build.local.psd1')
            $settings = Import-PowerShellDataFile -LiteralPath $config.FullName
            $profile = $settings.DefaultProfile
            $acbr = $settings.Profiles[$profile]
            $acbrRoot = [IO.Path]::GetFullPath($acbr.ACBrRoot, $config.DirectoryName)
            $paths = @([IO.Path]::GetFullPath($acbr.ACBrDcuPath, $acbrRoot)) +
                @(Resolve-SearchPaths $settings.AdditionalUnitPaths $config.DirectoryName)
            $values['HwNfeDxBuild'] = 'true'
            $values['HwNfeDxUnitPath'] = $paths -join ';'
            $values['HwNfeDxDcuOutput'] = "output\$profile\$Configuration\dcu"
            $projectResources += @(
                (Join-Path $acbrRoot 'Fontes\ACBrDFe\ACBrNFe')
                (Join-Path $acbrRoot 'Fontes\ACBrDFe\ACBrNFSeX')
            )
        }
        foreach ($group in $xml.SelectNodes("//*[local-name()='PropertyGroup']")) {
            $condition = $group.GetAttribute('Condition')
            if ($condition -and -not (
                ($condition -match "^\s*'\$\(([^)]+)\)'\s*!=\s*''\s*$" -and $Matches[1] -in $active) -or
                ($condition -match 'HwNfeDxBuild' -and $values['HwNfeDxBuild'] -eq 'true')
            )) { continue }
            foreach ($property in $group.ChildNodes) {
                $name = $property.LocalName
                if ($name -notmatch '^(SPRING4D_ROOT|DCC_(DcuOutput|UnitSearchPath|IncludePath|ResourcePath|Namespace|Define|UnitAlias|Optimize|GenerateStackFrames|DebugInformation|LocalDebugSymbols|SymbolReferenceInfo))$') { continue }
                $values[$name] = [regex]::Replace($property.InnerText, '\$\(([^)]+)\)', {
                    param($match)
                    $key = $match.Groups[1].Value
                    [string]($values[$key] ?? [Environment]::GetEnvironmentVariable($key))
                })
                if ($name -eq 'SPRING4D_ROOT' -and $env:SPRING4D_ROOT) { $values[$name] = $env:SPRING4D_ROOT }
            }
        }
        $output = Resolve-SearchPaths @($values['DCC_DcuOutput']) $base
        $projectPaths += @(Resolve-SearchPaths ($values['DCC_UnitSearchPath'] -split ';') $base)
        $projectIncludes += @(Resolve-SearchPaths ($values['DCC_IncludePath'] -split ';') $base)
        $projectResources += @(Resolve-SearchPaths ($values['DCC_ResourcePath'] -split ';') $base)
        $namespaces = $values['DCC_Namespace'] ?? $namespaces
        $definitions = @($values['DCC_Define'] -split ';' | Where-Object { $_ })
        $outputSwitch = '-NU'
        $compilerOptions = @("-NS$namespaces")
        if ($values['DCC_UnitAlias']) { $compilerOptions += "-A$($values['DCC_UnitAlias'].TrimEnd(';'))" }
        $directives = @{
            DCC_Optimize = 'O'
            DCC_GenerateStackFrames = 'W'
            DCC_DebugInformation = 'D'
            DCC_LocalDebugSymbols = 'L'
            DCC_SymbolReferenceInfo = 'Y'
        }
        foreach ($property in $directives.Keys) {
            if ($values.ContainsKey($property)) {
                $state = if ($values[$property] -in @('0', 'false')) { '-' } else { '+' }
                $compilerOptions += '-$' + $directives[$property] + $state
            }
        }
    }

    $dcc = Get-Item -LiteralPath (Join-Path $DelphiBin 'dcc32.exe')
    if (-not $output) { throw "Diretório de DCUs não configurado em $($project.Name)." }
    $callDirectory = (Get-Location).ProviderPath
    $extraUnits = @(Resolve-SearchPaths $UnitPath $callDirectory)
    $extraIncludes = @(Resolve-SearchPaths $IncludePath $callDirectory)
    $unitDirectories = $extraUnits + $projectPaths + @($output) + $libraries
    $includeDirectories = @($unit.DirectoryName, $base) + $extraIncludes + $extraUnits + $projectIncludes + $projectPaths
    $resourceDirectories = @($unit.DirectoryName, $base) + $projectResources
    $includeDirectories = @($includeDirectories | Select-Object -Unique)
    $resourceDirectories = @($resourceDirectories | Select-Object -Unique)
    $target = if ($project) { $project.BaseName } else { $Compiler }
    [void][IO.Directory]::CreateDirectory($output)
    $scratchRoot = [IO.Directory]::CreateDirectory((Join-Path $root '.temp')).FullName
    $scratch = [IO.Directory]::CreateDirectory((Join-Path $scratchRoot ('unit-' + [guid]::NewGuid().ToString('N'))))
    try {
        $binaryPaths = @(Get-BinarySearchPaths $unitDirectories $scratch.FullName) + $packageDirectories
        [IO.File]::Copy($unit.FullName, (Join-Path $scratch.FullName $unit.Name))
        $compilerOptions += @('--no-config', '-Q', "$outputSwitch$output", "-U$($binaryPaths -join ';')",
            "-I$($includeDirectories -join ';')", "-R$($resourceDirectories -join ';')")
        if ($definitions) { $compilerOptions += "-D$($definitions -join ';')" }

        Write-Host "Compilando $($unit.FullName) ($target, $Configuration/Win32)"
        Push-Location -LiteralPath $scratch.FullName
        try {
            & $dcc.FullName @compilerOptions $unit.Name
            $code = $LASTEXITCODE
        }
        finally { Pop-Location }
    }
    finally {
        if ($scratch.Parent.FullName -eq $scratchRoot) {
            Remove-Item -LiteralPath $scratch.FullName -Recurse
        }
    }
    if ($code -eq 0) { Write-Host "DCU: $(Join-Path $output ($unit.BaseName + '.dcu'))" }
    exit $code
}
catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
