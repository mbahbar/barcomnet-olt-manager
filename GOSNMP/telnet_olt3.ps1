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
    Send-Data $user
    $r = Read-Stream -delay 1500
    Send-Data $pass
    $r = Read-Stream -delay 2000

    # Enable mode
    Send-Data "enable"
    $r = Read-Stream -delay 1500

    # Get top-level help
    Write-Host "=== SHOW ? ==="
    Send-Data "show ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Show interface help
    Write-Host "`n=== SHOW INTERFACE ? ==="
    Send-Data "show interface ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # show interface pon ?
    Write-Host "`n=== SHOW INTERFACE PON ? ==="
    Send-Data "show interface pon ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # show interface pon 1
    Write-Host "`n=== SHOW INTERFACE PON 1 ==="
    Send-Data "show interface pon 1"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # show interface pon 2
    Write-Host "`n=== SHOW INTERFACE PON 2 ==="
    Send-Data "show interface pon 2"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # configure terminal help
    Write-Host "`n=== CONFIGURE ? ==="
    Send-Data "configure ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Try pon database
    Write-Host "`n=== PON DATABASE (config mode) ==="
    Send-Data "configure terminal"
    $r = Read-Stream -delay 1500
    Write-Host $r

    Send-Data "pon database"
    $r = Read-Stream -delay 1500
    Write-Host $r

    # Show help inside pon database
    Send-Data "?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # show ont type-mapping inside pon database context
    Write-Host "`n=== ONT TYPE-MAPPING ? ==="
    Send-Data "ont type-mapping ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Exit
    Send-Data "end"
    $r = Read-Stream -delay 1000

    Write-Host "`n--- Exploration Complete ---"
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
