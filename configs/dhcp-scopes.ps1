<#
.SYNOPSIS
    Reference DHCP scope configuration for the Network Engineering Lab.

.DESCRIPTION
    Run on a Windows Server with the DHCP role and RSAT DHCP cmdlets.
    This is documentation-as-code: review names, addresses, and approvals
    before running it in a real environment.

.NOTES
    Author: Cole Scott
#>

[CmdletBinding()]
param(
    [string]$ComputerName = 'dhcp01.branch.example.internal',
    [string]$DomainName = 'branch.example.internal',
    [string[]]$DnsServers = @('10.20.30.10', '10.20.30.11'),
    [string[]]$NtpServers = @('10.20.30.10', '10.20.30.11')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module DhcpServer -ErrorAction Stop

$scopes = @(
    [pscustomobject]@{
        Name         = 'VLAN10-USERS'
        ScopeId      = '10.20.10.0'
        StartRange   = '10.20.10.100'
        EndRange     = '10.20.10.200'
        SubnetMask   = '255.255.255.0'
        Router       = '10.20.10.1'
        Lease        = New-TimeSpan -Hours 8
    },
    [pscustomobject]@{
        Name         = 'VLAN20-VOICE'
        ScopeId      = '10.20.20.0'
        StartRange   = '10.20.20.100'
        EndRange     = '10.20.20.150'
        SubnetMask   = '255.255.255.0'
        Router       = '10.20.20.1'
        Lease        = New-TimeSpan -Hours 8
    },
    [pscustomobject]@{
        Name         = 'VLAN40-GUEST'
        ScopeId      = '10.20.40.0'
        StartRange   = '10.20.40.100'
        EndRange     = '10.20.40.200'
        SubnetMask   = '255.255.255.0'
        Router       = '10.20.40.1'
        Lease        = New-TimeSpan -Hours 2
    }
)

foreach ($scope in $scopes) {
    $existing = Get-DhcpServerv4Scope -ComputerName $ComputerName -ScopeId $scope.ScopeId -ErrorAction SilentlyContinue

    if (-not $existing) {
        Add-DhcpServerv4Scope `
            -ComputerName $ComputerName `
            -Name $scope.Name `
            -StartRange $scope.StartRange `
            -EndRange $scope.EndRange `
            -SubnetMask $scope.SubnetMask `
            -State Active

        Write-Verbose "Created scope $($scope.Name)"
    }
    else {
        Write-Verbose "Scope $($scope.Name) already exists"
    }

    Set-DhcpServerv4Scope `
        -ComputerName $ComputerName `
        -ScopeId $scope.ScopeId `
        -LeaseDuration $scope.Lease

    Set-DhcpServerv4OptionValue `
        -ComputerName $ComputerName `
        -ScopeId $scope.ScopeId `
        -Router $scope.Router `
        -DnsServer $DnsServers `
        -DnsDomain $DomainName `
        -NtpServer $NtpServers
}

# Option 150 tells IP phones where to find the TFTP server.
Set-DhcpServerv4OptionValue `
    -ComputerName $ComputerName `
    -ScopeId '10.20.20.0' `
    -OptionId 150 `
    -Value '10.20.20.10'

# The server VLAN is static; no DHCP scope is created for 10.20.30.0/24.
Write-Host "DHCP scopes configured on $ComputerName"
