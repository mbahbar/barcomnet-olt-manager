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

    # ============================================
    # STEP 1: Find correct syntax for delete type-mapping
    # ============================================
    Write-Host "=== STEP 1: NO ONT TYPE-MAPPING ? ==="
    Send-Data "no ont type-mapping ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "no ont type-mapping vendor ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "no ont type-mapping vendor ALCL ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "no ont type-mapping vendor ALCL equipment ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "no ont type-mapping vendor ALCL equipment G-0425G-H ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Try delete with full syntax
    Write-Host "`n=== TRY DELETE MAPPING ==="
    Send-Data "no ont type-mapping vendor ALCL equipment G-0425G-H"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # ============================================
    # STEP 2: Go to pon 2, find correct delete ONT syntax
    # ============================================
    Send-Data "interface pon 2"
    $r = Read-Stream -delay 1000

    Write-Host "`n=== NO ONT ? ==="
    Send-Data "no ont ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Write-Host "`n=== ONT ? (top level) ==="
    Send-Data "ont ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Try: no ont 2
    Write-Host "`n=== TRY: NO ONT 2 ==="
    Send-Data "no ont 2"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Try: ont delete ?
    Write-Host "`n=== ONT DELETE ? ==="
    Send-Data "ont delete ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Try: no ont add 2
    Write-Host "`n=== TRY: NO ONT ADD 2 ==="
    Send-Data "no ont add ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "no ont add 2"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "end"
    $r = Read-Stream -delay 1000

    Write-Host "`n--- Syntax Discovery Complete ---"
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
