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

    $buffer = New-Object byte[] 16384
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

    # Login & Enable
    $banner = Read-Stream -delay 2000
    Send-Data $user
    $r = Read-Stream -delay 1500
    Send-Data $pass
    $r = Read-Stream -delay 2000
    Send-Data "enable"
    $r = Read-Stream -delay 1500
    Send-Data "configure terminal"
    $r = Read-Stream -delay 1000
    Send-Data "pon database"
    $r = Read-Stream -delay 1000
    Send-Data "interface pon 2"
    $r = Read-Stream -delay 1000

    # 1. Check Nokia ONT statistics
    Write-Host "=== SHOW ONT STATISTICS (PON 2) ==="
    Send-Data "show ont statistics"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # 2. Check pon-status
    Write-Host "`n=== SHOW PON-STATUS ==="
    Send-Data "show pon-status"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # 3. Go into ONT 2 config context
    Write-Host "`n=== ONT 2 CONFIG HELP ==="
    Send-Data "ont 2"
    $r = Read-Stream -delay 1000
    Write-Host $r

    Send-Data "?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # 4. Check wan-config help
    Write-Host "`n=== WAN-CONFIG ? ==="
    Send-Data "wan-config ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # 5. Check wan-config mode options
    Write-Host "`n=== WAN-CONFIG 0 ENABLE MODE ? ==="
    Send-Data "wan-config 0 enable mode ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # 6. Check bridge mode syntax
    Write-Host "`n=== WAN-CONFIG 0 ENABLE MODE BRIDGE ? ==="
    Send-Data "wan-config 0 enable mode bridge ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Write-Host "`n=== WAN-CONFIG BRIDGE TYPE ? ==="
    Send-Data "wan-config 0 enable mode bridge type ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Write-Host "`n=== WAN-CONFIG BRIDGE TYPE INTERNET ? ==="
    Send-Data "wan-config 0 enable mode bridge type internet ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Write-Host "`n=== WAN-CONFIG BRIDGE INTERNET VLAN ? ==="
    Send-Data "wan-config 0 enable mode bridge type internet vlan ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # 7. Check port-vlan options
    Write-Host "`n=== PORT-VLAN ? ==="
    Send-Data "port-vlan ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # 8. Check port-vlan veip1 mode options
    Write-Host "`n=== PORT-VLAN VEIP1 MODE ? ==="
    Send-Data "port-vlan veip1 mode ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "exit"
    $r = Read-Stream -delay 1000

    # 9. Compare: look at a WORKING ONT config (e.g. ONT 1 on PON 2 - Fiberhome)
    Write-Host "`n=== RUNNING CONFIG PON 2 (for comparison) ==="
    Send-Data "show running-config"
    $r = Read-Stream -delay 4000
    Write-Host $r
    # continue reading
    for ($i = 0; $i -lt 3; $i++) {
        Send-Data " "
        $chunk = Read-Stream -delay 2000
        Write-Host $chunk
        if ($chunk -match "End of system") { break }
    }

    Send-Data "end"
    $r = Read-Stream -delay 1000

    Write-Host "`n--- Diagnostic Complete ---"
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
