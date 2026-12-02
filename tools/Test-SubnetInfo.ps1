#Requires -Version 7.0

<#
.SYNOPSIS
    Smoke tests for Get-SubnetInfo.ps1.

.NOTES
    Author: Cole Scott
#>
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$scriptPath = Join-Path $PSScriptRoot 'Get-SubnetInfo.ps1'

$cases = @(
    @{
        Cidr = '10.20.10.0/24'; Network = '10.20.10.0'; Broadcast = '10.20.10.255'
        FirstHost = '10.20.10.1'; LastHost = '10.20.10.254'; UsableHosts = 254
        SubnetMask = '255.255.255.0'; WildcardMask = '0.0.0.255'
    },
    @{
        Cidr = '10.255.0.0/30'; Network = '10.255.0.0'; Broadcast = '10.255.0.3'
        FirstHost = '10.255.0.1'; LastHost = '10.255.0.2'; UsableHosts = 2
        SubnetMask = '255.255.255.252'; WildcardMask = '0.0.0.3'
    },
    @{
        Cidr = '10.20.10.42/32'; Network = '10.20.10.42'; Broadcast = '10.20.10.42'
        FirstHost = '10.20.10.42'; LastHost = '10.20.10.42'; UsableHosts = 1
        SubnetMask = '255.255.255.255'; WildcardMask = '0.0.0.0'
    },
    @{
        Cidr = '0.0.0.0/0'; Network = '0.0.0.0'; Broadcast = '255.255.255.255'
        FirstHost = '0.0.0.1'; LastHost = '255.255.255.254'; UsableHosts = 4294967294
        SubnetMask = '0.0.0.0'; WildcardMask = '255.255.255.255'
    }
)

foreach ($case in $cases) {
    $result = & $scriptPath -Cidr $case.Cidr

    foreach ($property in @('Network', 'Broadcast', 'FirstHost', 'LastHost', 'UsableHosts', 'SubnetMask', 'WildcardMask')) {
        if ($result.$property -ne $case[$property]) {
            throw "FAILED $($case.Cidr): $property expected '$($case[$property])', got '$($result.$property)'"
        }
    }

    Write-Host "PASS $($case.Cidr)"
}

$threw = $false
try {
    & $scriptPath -Cidr '999.1.1.1/24' | Out-Null
}
catch {
    $threw = $true
}

if (-not $threw) {
    throw 'FAILED: invalid CIDR should have thrown'
}

Write-Host 'PASS invalid CIDR rejected'
Write-Host "All subnet tests passed."
