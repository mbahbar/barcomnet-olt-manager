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

    # Enable mode (no password needed based on previous test)
    Send-Data "enable"
    $r = Read-Stream -delay 1500
    Write-Host $r

    # Disable paging
    Send-Data "terminal length 0"
    $r = Read-Stream -delay 1500
    Write-Host $r

    # Show help for pon commands
    Write-Host "`n=== SHOW PON ? (help) ==="
    Send-Data "show pon ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Try show ont info
    Write-Host "`n=== SHOW ONT INFO PON 1 ==="
    Send-Data "show ont info pon 1"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Try show ont status
    Write-Host "`n=== SHOW ONT STATUS PON 1 ==="
    Send-Data "show ont status pon 1"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Try show ont status pon 2
    Write-Host "`n=== SHOW ONT STATUS PON 2 ==="
    Send-Data "show ont status pon 2"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Show unconfigured
    Write-Host "`n=== SHOW ONT UNCFG ==="
    Send-Data "show ont uncfg"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Try alternative: show ont autofind
    Write-Host "`n=== SHOW ONT AUTOFIND ==="
    Send-Data "show ont autofind"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Show ont type-mapping
    Write-Host "`n=== SHOW ONT TYPE-MAPPING ==="
    Send-Data "show ont type-mapping"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Show pon database help
    Write-Host "`n=== SHOW PON DATABASE ==="
    Send-Data "show pon database"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Show interface pon 2 ont 2 (the Nokia one)
    Write-Host "`n=== SHOW ONT DETAIL PON 2 ONT 2 (NOKIA) ==="
    Send-Data "show ont detail pon 2 ont 2"
    $r = Read-Stream -delay 3000
    Write-Host $r

    Write-Host "`n--- Exploration Complete ---"
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
