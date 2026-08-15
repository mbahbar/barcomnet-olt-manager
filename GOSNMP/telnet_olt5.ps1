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

    # ---- Explore ont type-mapping full syntax ----
    Write-Host "=== ONT TYPE-MAPPING FULL SYNTAX ==="
    Send-Data "ont type-mapping vendor ALCL equipment G-0425G-H product-code ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "ont type-mapping vendor ALCL equipment G-0425G-H product-code 0 ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "ont type-mapping vendor ALCL equipment G-0425G-H product-code 0 type ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # ---- Go to interface pon 1 ----
    Send-Data "interface pon 1"
    $r = Read-Stream -delay 1000

    Write-Host "`n=== PON 1: ONT STATUS INFO ==="
    Send-Data "show ont status-info"
    $r = Read-Stream -delay 4000
    Write-Host $r

    Write-Host "`n=== PON 1: ONT BASIC INFO ==="
    Send-Data "show ont basic-info"
    $r = Read-Stream -delay 4000
    Write-Host $r

    Write-Host "`n=== PON 1: ONT UNAUTH INFO ==="
    Send-Data "show ont unauth-info"
    $r = Read-Stream -delay 3000
    Write-Host $r

    Write-Host "`n=== PON 1: ONT OPTICAL ==="
    Send-Data "show ont optical-transceiver"
    $r = Read-Stream -delay 4000
    Write-Host $r

    # ---- Go to interface pon 2 ----
    Send-Data "exit"
    $r = Read-Stream -delay 1000
    Send-Data "interface pon 2"
    $r = Read-Stream -delay 1000

    Write-Host "`n=== PON 2: ONT STATUS INFO ==="
    Send-Data "show ont status-info"
    $r = Read-Stream -delay 4000
    Write-Host $r

    Write-Host "`n=== PON 2: ONT BASIC INFO ==="
    Send-Data "show ont basic-info"
    $r = Read-Stream -delay 4000
    Write-Host $r

    Write-Host "`n=== PON 2: ONT UNAUTH INFO ==="
    Send-Data "show ont unauth-info"
    $r = Read-Stream -delay 3000
    Write-Host $r

    Write-Host "`n=== PON 2: ONT OPTICAL ==="
    Send-Data "show ont optical-transceiver"
    $r = Read-Stream -delay 4000
    Write-Host $r

    Write-Host "`n=== PON 2: ONT AUTH INFO ==="
    Send-Data "show ont auth-info"
    $r = Read-Stream -delay 4000
    Write-Host $r

    Send-Data "end"
    $r = Read-Stream -delay 1000

    Write-Host "`n--- Full Status Exploration Complete ---"
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
