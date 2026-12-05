#Requires -Version 7.5
<#
.SYNOPSIS
Verifica o build do MirrorPacote no Delphi Rio/Win32.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string] $ProjectRoot = (Join-Path $PSScriptRoot '..\..'),
    [string] $ConfigPath,
    [string] $Profile,
    [ValidateSet('Debug', 'Release')] [string] $Configuration = 'Debug',
    [string] $OutRoot,
    [string] $DelphiBin = (Join-Path ([Environment]::GetEnvironmentVariable('ProgramFiles(x86)')) 'Embarcadero\Studio\20.0\bin')
)

$ErrorActionPreference = 'Stop'
try {
    $root = (Resolve-Path -LiteralPath $ProjectRoot).ProviderPath
    $projectFile = Get-Item -LiteralPath (Join-Path $root 'Modern\package\MirrorPacote.dproj')
    $rsVars = Get-Item -LiteralPath (Join-Path $DelphiBin 'rsvars.bat')
    if ($rsVars.FullName.Contains('%')) { throw 'O caminho do Delphi nao pode conter % ao carregar rsvars.bat.' }
    if (-not $ConfigPath) { $ConfigPath = Join-Path $root '_automation\config\build.local.psd1' }
    if (-not (Test-Path -LiteralPath $ConfigPath -PathType Leaf)) {
        throw "Configuração de build não encontrada: $ConfigPath. Copie build.exemplo.psd1 para build.local.psd1."
    }
    $configFile = Get-Item -LiteralPath $ConfigPath
    $settings = Import-PowerShellDataFile -LiteralPath $configFile.FullName
    if (-not $Profile) { $Profile = $settings.DefaultProfile }
    if ($Profile -notmatch '^[a-zA-Z0-9][a-zA-Z0-9_-]*\z' -or -not $settings.Profiles.ContainsKey($Profile)) {
        throw "Perfil de build inválido: '$Profile'."
    }

    $selected = $settings.Profiles[$Profile]
    $acbrRoot = [IO.Path]::GetFullPath($selected.ACBrRoot, $configFile.DirectoryName)
    $acbrDcus = [IO.Path]::GetFullPath($selected.ACBrDcuPath, $acbrRoot)
    if (-not (Test-Path -LiteralPath (Join-Path $acbrDcus 'ACBrNFe.dcu') -PathType Leaf)) {
        throw "DCUs do ACBr para Rio/Win32 não encontrados em $acbrDcus."
    }

    if (-not $OutRoot) { 
      $dcuOutput = Join-Path $root "Modern\package\Win32\$Configuration" 
      $exeOutput = Join-Path $root 'bpl'
    } else {
        $OutRoot = Join-Path $root ".temp\build-mirror\$Profile\$Configuration"
        $dcuOutput = Join-Path $OutRoot 'dcu'
        $exeOutput = Join-Path $OutRoot 'exe'
    }
    $OutRoot = [IO.Path]::GetFullPath($OutRoot, $root)
    if (-not $PSCmdlet.ShouldProcess($OutRoot, "Compilar MirrorPacote ($Profile, $Configuration/Win32)")) { exit 0 }
    [void][IO.Directory]::CreateDirectory($dcuOutput)
    [void][IO.Directory]::CreateDirectory($exeOutput)

    $rioLib = Join-Path (Split-Path -Parent $rsVars.DirectoryName) 'lib\win32\release'
    $idePath = $settings.MirrorUnitPaths -join ';'
    if (-not $idePath) {
        try {
            $idePath = Get-ItemPropertyValue 'HKCU:\Software\Embarcadero\BDS\20.0\Library\Win32' 'Search Path' -ErrorAction Stop
        }
        catch {
            Write-Warning 'Caminho da biblioteca do Delphi indisponível. Se necessário, informe MirrorUnitPaths em build.local.psd1.'
        }
    }
    $idePaths = @($idePath -split ';' | ForEach-Object Trim | Where-Object {
        $_ -and $_ -notmatch '(?i)[\\/]acbr[^\\/]*[\\/](fontes|lib[\\/]delphi[\\/]libd26)([\\/]|$)'
    })
    $localPaths = @($settings.AdditionalUnitPaths | Where-Object { $_ } | ForEach-Object {
        [IO.Path]::GetFullPath($_, $configFile.DirectoryName)
    })
    $resourcePaths = @(
        'ACBrDFe\ACBrNFe'
        'ACBrDFe\ACBrNFe\DANFE\NFe\Fortes'
        'ACBrDFe\ACBrNFe\DANFE\NFCe\Fortes'
        'ACBrDFe\ACBrNFSe'
        'ACBrDFe\ACBrNFSe\DANFSE\Fortes'
        'ACBrDFe\ACBrNFSeX'
        'ACBrDFe\ACBrNFSeX\DANFSE\Fortes'
        'ACBrDFe\ACBrMDFe'
        'ACBrDFe\ACBrMDFe\DAMDFE\Fortes'
        'ACBrSerial'
    ) | ForEach-Object { Join-Path $acbrRoot "Fontes\$_" }
    $libraryPaths = @($acbrDcus, $rioLib) + $localPaths + $idePaths
    $build = [Diagnostics.ProcessStartInfo]::new($env:ComSpec)
    $build.WorkingDirectory = $root
    $build.UseShellExecute = $false
    $build.Environment['HW_MIRROR_RSVARS'] = $rsVars.FullName
    $build.Environment['HW_MIRROR_CONFIG'] = $Configuration
    $build.Environment['HW_MIRROR_DCU'] = $dcuOutput
    $build.Environment['HW_MIRROR_EXE'] = $exeOutput
    $build.Environment['DelphiLibraryPath'] = ($libraryPaths | Select-Object -Unique) -join ';'
    $build.Environment['DCC_ResourcePath'] = (($resourcePaths + $libraryPaths) | Select-Object -Unique) -join ';'
    try { $ideVariables = Get-ItemProperty 'HKCU:\Software\Embarcadero\BDS\20.0\Environment Variables' -ErrorAction Stop }
    catch { $ideVariables = $null }
    foreach ($reference in [regex]::Matches($build.Environment['DelphiLibraryPath'], '\$\(([a-zA-Z_][a-zA-Z_0-9]*)\)')) {
        $name = $reference.Groups[1].Value
        if ($ideVariables -and $ideVariables.PSObject.Properties[$name] -and -not $build.Environment.ContainsKey($name)) {
            $build.Environment[$name] = [string] $ideVariables.$name
        }
    }
    $build.Arguments = '/d /v:off /c call "%HW_MIRROR_RSVARS%" && msbuild.exe Modern\package\MirrorPacote.dproj /t:Build /p:Config=%HW_MIRROR_CONFIG% /p:Platform=Win32 /p:DCC_DebugDCUs=false /p:DCC_ForceExecute=true "/p:DCC_DcuOutput=%HW_MIRROR_DCU%" "/p:DCC_ExeOutput=%HW_MIRROR_EXE%" /nologo /v:minimal'

    Write-Host "Compilando $($projectFile.Name) ($Configuration/Win32), perfil $Profile"
    $process = [Diagnostics.Process]::Start($build)
    try {
        $process.WaitForExit()
        $code = $process.ExitCode
    }
    finally { $process.Dispose() }
    if ($code -ne 0) { exit $code }
    $executable = Join-Path $exeOutput 'MirrorPacote.exe'
    if (-not (Test-Path -LiteralPath $executable -PathType Leaf)) {
        throw "O build terminou sem gerar o executável esperado: $executable"
    }
    Write-Host "Executável compilado: $executable"
    Write-Host "DCUs: $dcuOutput"
    exit 0
}
catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
