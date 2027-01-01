param(
    [Parameter(Position = 0, Mandatory = $true, HelpMessage = "Target print server in address:port format")]
    [string]$Target,

    [Parameter(Position = 1, Mandatory = $false)]
    [string]$Message = ""
)

# Parse IP/Hostname and Port (defaults to 9100 if port is omitted)
if ($Target -match "^([^:]+):(\d+)$") {
    $ServerIP = $matches[1]
    $Port = [int]$matches[2]
} else {
    $ServerIP = $Target
    $Port = 9100
}

# Build default test payload with target address and timestamp if Message is empty
if ([string]::IsNullOrWhiteSpace($Message)) {
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Message = "Hello WR703N Print Server ($ServerIP`:$Port @ $Timestamp)!`n"
} elseif (-not $Message.EndsWith("`n")) {
    $Message += "`n"
}

$Client = $null
try {
    Write-Host "Connecting to $ServerIP`:$Port ..." -ForegroundColor Cyan
    $Client = New-Object System.Net.Sockets.TcpClient

    # 3-second connection timeout to avoid hanging on unreachable hosts
    $ConnectTask = $Client.ConnectAsync($ServerIP, $Port)
    if (-not $ConnectTask.Wait(3000)) {
        throw "Connection timed out after 3s. Check target IP, firewall port 9100, or p910nd status."
    }

    $Stream = $Client.GetStream()
    $Bytes = [System.Text.Encoding]::UTF8.GetBytes($Message)
    $Stream.Write($Bytes, 0, $Bytes.Length)
    $Stream.Flush()

    Write-Host "Success! Sent $($Bytes.Length) bytes:" -ForegroundColor Green
    Write-Host $Message.TrimEnd() -ForegroundColor Gray
    Write-Host "Please check on your router via SSH: root@wr703n:~# cat /dev/usb/lp0" -ForegroundColor Yellow
}
catch {
    Write-Host "Failed: $($_.Exception.Message)" -ForegroundColor Red
}
finally {
    if ($Client -ne $null) {
        $Client.Close()
    }
}
