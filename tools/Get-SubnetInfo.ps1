#Requires -Version 7.0

<#
.SYNOPSIS
    Calculates IPv4 subnet details from CIDR notation.

.DESCRIPTION
    Demonstrates the subnet math used in the IP plan: network address,
    broadcast address, host range, masks, and usable host count.

.EXAMPLE
    ./Get-SubnetInfo.ps1 -Cidr 10.20.10.0/24

.EXAMPLE
    '10.255.0.0/30', '10.20.40.0/24' | ./Get-SubnetInfo.ps1

.NOTES
    Author: Cole Scott
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
    [Alias('Subnet')]
    [string]$Cidr
)

begin {
    Set-StrictMode -Version Latest
    $ErrorActionPreference = 'Stop'

    function ConvertTo-UInt32 {
        param([System.Net.IPAddress]$Address)
        $bytes = $Address.GetAddressBytes()
        [Array]::Reverse($bytes)
        [BitConverter]::ToUInt32($bytes, 0)
    }

    function ConvertFrom-UInt32 {
        param([uint32]$Value)
        $bytes = [BitConverter]::GetBytes($Value)
        [Array]::Reverse($bytes)
        [System.Net.IPAddress]::new($bytes)
    }
}

process {
    if ($Cidr -notmatch '^(?<address>\d{1,3}(?:\.\d{1,3}){3})/(?<prefix>\d{1,2})$') {
        throw "CIDR must look like 10.20.10.0/24. Received: $Cidr"
    }

    $addressText = $Matches['address']
    $prefixLength = [int]$Matches['prefix']

    if ($prefixLength -lt 0 -or $prefixLength -gt 32) {
        throw "Prefix length must be between 0 and 32. Received: $prefixLength"
    }

    $address = $null
    if (-not [System.Net.IPAddress]::TryParse($addressText, [ref]$address) -or
        $address.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork) {
        throw "Invalid IPv4 address: $addressText"
    }

    $ipValue = ConvertTo-UInt32 -Address $address
    $mask = if ($prefixLength -eq 0) {
        [uint32]0
    }
    else {
        [uint32](([uint64]4294967295 -shl (32 - $prefixLength)) -band [uint64]4294967295)
    }
    $wildcard = [uint32]($mask -bxor [uint32]::MaxValue)
    $network = [uint32]($ipValue -band $mask)
    $broadcast = [uint32]($network -bor $wildcard)
    $total = [uint64][Math]::Pow(2, 32 - $prefixLength)

    if ($prefixLength -eq 32) {
        $firstHost = $network
        $lastHost = $network
        $usable = 1
    }
    elseif ($prefixLength -eq 31) {
        $firstHost = $network
        $lastHost = $broadcast
        $usable = 2
    }
    else {
        $firstHost = [uint32]($network + 1)
        $lastHost = [uint32]($broadcast - 1)
        $usable = [uint64]($total - 2)
    }

    $isPrivate = ($ipValue -band [uint32]4278190080) -eq [uint32]167772160 -or
        ($ipValue -band [uint32]4293918720) -eq [uint32]2886729728 -or
        ($ipValue -band [uint32]4294901760) -eq [uint32]3232235520

    [pscustomobject]@{
        PSTypeName    = 'NetworkEngineeringLab.SubnetInfo'
        Cidr          = "$addressText/$prefixLength"
        Network       = (ConvertFrom-UInt32 -Value $network).IPAddressToString
        Broadcast     = (ConvertFrom-UInt32 -Value $broadcast).IPAddressToString
        FirstHost     = (ConvertFrom-UInt32 -Value $firstHost).IPAddressToString
        LastHost      = (ConvertFrom-UInt32 -Value $lastHost).IPAddressToString
        UsableHosts   = $usable
        TotalAddresses = $total
        SubnetMask    = (ConvertFrom-UInt32 -Value $mask).IPAddressToString
        WildcardMask  = (ConvertFrom-UInt32 -Value $wildcard).IPAddressToString
        PrefixLength  = $prefixLength
        IsPrivate     = $isPrivate
    }
}
