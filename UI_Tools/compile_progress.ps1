param(
	[string]$SmokeDir,
    [string]$Smoke,
    [string]$TopFile,
    [string]$Top,
	[string]$Interface,
	[string]$DUT,
    [string]$Snapshot,
    [string]$LogDir
)

$ErrorActionPreference = "Stop"

if (!(Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir | Out-Null
}

function Repeat-Char([int]$Code, [int]$Count) {
    if ($Count -le 0) {
        return ""
    }

    return -join (1..$Count | ForEach-Object {
        [char]$Code
    })
}

function Show-Bar(
    [string]$Text,
    [int]$Done,
    [ConsoleColor]$Color = [ConsoleColor]::Green,
    [switch]$NewLine
) {
    $Width = 12

    $Filled = Repeat-Char 0x2588 $Done
    $Empty  = Repeat-Char 0x2591 ($Width - $Done)

    Write-Host -NoNewline ("`r[COMPILE] {0,-24} |" -f $Text)
    Write-Host -NoNewline $Filled -ForegroundColor $Color
    Write-Host -NoNewline ($Empty + "|")

    if ($NewLine) {
        Write-Host ""
    }
}


Show-Bar "Analyzing SystemVerilog" 4

& xvlog -sv -L uvm $Smoke $TopFile $Interface $DUT > xvlog_console.log 2>&1

if ($LASTEXITCODE -ne 0) {
    Show-Bar "XVLOG FAILED" 4 Red -NewLine
	Write-Host "$Smoke  $Interface  $DUT"
    Get-Content xvlog_console.log
    exit 1
}


Show-Bar "Elaborating Simulation" 8

& xelab -L uvm -L xil_defaultlib $Top -s $Snapshot --timescale 1ns/1ps -debug typical > xelab_console.log 2>&1

if ($LASTEXITCODE -ne 0) {
    Show-Bar "XELAB FAILED" 8 Red -NewLine
    Get-Content xelab_console.log
    exit 1
}


Show-Bar "PASS" 12 Green -NewLine