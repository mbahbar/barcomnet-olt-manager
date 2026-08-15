$host_ip = "192.168.50.254"
$port = 23
$user = "admin"
$pass = "admin321"

try {
    $client = New-Object System.Net.Sockets.TcpClient
    $client.Connect($host_ip, $port)
    $stream = $client.GetStream()
    $stream.ReadTimeout = 8000
    $stream.WriteTimeout = 5000

    $buffer = New-Object byte[] 8192
    $encoding = [System.Text.Encoding]::ASCII

    function Read-Stream {
        param([int]$delay = 2000)
        Start-Sleep -Milliseconds $delay
        $result = ""
        while ($stream.DataAvailable) {
            $read = $stream.Read($buffer, 0, $buffer.Length)
            $chunk = $encoding.GetString($buffer, 0, $read)
            $clean = $chunk -replace '[^\x20-\x7E\r\n]', ''
            $result += $clean
        }
        return $result
    }

    function Send-Data($text) {
        $bytes = $encoding.GetBytes($text + "`r`n")
        $stream.Write($bytes, 0, $bytes.Length)
        $stream.Flush()
    }

    # Login
    $banner = Read-Stream -delay 2000
    Write-Host "=== BANNER ===" 
    Write-Host $banner

    Send-Data $user
    $r = Read-Stream -delay 1500
    Write-Host $r

    Send-Data $pass
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Enter enable mode
    Write-Host "`n=== ENTERING ENABLE MODE ==="
    Send-Data "enable"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # If password required for enable
    Send-Data "admin321"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Show ONU type list / profiles
    Write-Host "`n=== SHOW ONU TYPE LIST ==="
    Send-Data "show onu type all"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Try alternative command
    Write-Host "`n=== SHOW ONU PROFILE ==="
    Send-Data "show onu-profile all"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Show unconfigured ONU (ONT yang belum terdaftar)
    Write-Host "`n=== SHOW UNCONFIGURED ONU ==="
    Send-Data "show pon onu uncfg"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Show PON port 1 status
    Write-Host "`n=== SHOW PON 0/1 ONU STATUS ==="
    Send-Data "show pon onu-status gpon 0/1"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Show PON port 2 status
    Write-Host "`n=== SHOW PON 0/2 ONU STATUS ==="
    Send-Data "show pon onu-status gpon 0/2"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Show running config
    Write-Host "`n=== SHOW RUNNING CONFIG (partial) ==="
    Send-Data "show running-config"
    Start-Sleep -Milliseconds 2000
    # Read multiple chunks for long output
    $fullConfig = ""
    for ($i = 0; $i -lt 5; $i++) {
        $chunk = Read-Stream -delay 1500
        $fullConfig += $chunk
        if ($chunk -match "end" -or $chunk -eq "") { break }
        # Send space to continue paging if needed
        Send-Data " "
    }
    Write-Host $fullConfig

    Write-Host "`n--- OLT Exploration Complete ---"
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
