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

    # Login & Enable
    $banner = Read-Stream -delay 2000
    Send-Data $user
    $r = Read-Stream -delay 1500
    Send-Data $pass
    $r = Read-Stream -delay 2000
    Send-Data "enable"
    $r = Read-Stream -delay 1500

    # --- ENABLE MODE: explore show commands ---
    Write-Host "=== SHOW STATUS ? ==="
    Send-Data "show status ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Write-Host "`n=== SHOW STATUS PON 1 ==="
    Send-Data "show status pon 1"
    $r = Read-Stream -delay 3000
    Write-Host $r

    Write-Host "`n=== SHOW STATUS PON 2 ==="
    Send-Data "show status pon 2"
    $r = Read-Stream -delay 3000
    Write-Host $r

    Write-Host "`n=== SHOW OPTICAL-TRANSCEIVER ? ==="
    Send-Data "show optical-transceiver ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Write-Host "`n=== SHOW OPTICAL-TRANSCEIVER PON 2 ==="
    Send-Data "show optical-transceiver pon 2"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # --- CONFIG MODE: pon database ---
    Send-Data "configure terminal"
    $r = Read-Stream -delay 1000
    Send-Data "pon database"
    $r = Read-Stream -delay 1000

    # Explore show inside pon database
    Write-Host "`n=== SHOW ? (inside pon database) ==="
    Send-Data "show ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Explore ont sub-commands
    Write-Host "`n=== ONT ? ==="
    Send-Data "ont ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Explore ont type-mapping full syntax
    Write-Host "`n=== ONT TYPE-MAPPING VENDOR ? ==="
    Send-Data "ont type-mapping vendor ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Let's see the full syntax by going deeper
    Write-Host "`n=== ONT TYPE-MAPPING VENDOR ALCL ? ==="
    Send-Data "ont type-mapping vendor ALCL ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Write-Host "`n=== ONT TYPE-MAPPING VENDOR ALCL EQUIPMENT ? ==="
    Send-Data "ont type-mapping vendor ALCL equipment ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Write-Host "`n=== ONT TYPE-MAPPING VENDOR ALCL EQUIPMENT G-0425G-H ? ==="
    Send-Data "ont type-mapping vendor ALCL equipment G-0425G-H ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Explore interface pon inside config
    Write-Host "`n=== INTERFACE ? (inside pon-database) ==="
    Send-Data "interface ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "exit"
    $r = Read-Stream -delay 1000

    # Go into interface pon 2 to check ONT status
    Write-Host "`n=== INTERFACE PON 2 ==="
    Send-Data "interface pon 2"
    $r = Read-Stream -delay 1500
    Write-Host $r

    # Show help inside interface pon
    Write-Host "`n=== ? (inside interface pon 2) ==="
    Send-Data "?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # show inside interface pon 2
    Write-Host "`n=== SHOW ? (inside interface pon 2) ==="
    Send-Data "show ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # show ont ?
    Write-Host "`n=== SHOW ONT ? ==="
    Send-Data "show ont ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "end"
    $r = Read-Stream -delay 1000

    Write-Host "`n--- Exploration Complete ---"
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
