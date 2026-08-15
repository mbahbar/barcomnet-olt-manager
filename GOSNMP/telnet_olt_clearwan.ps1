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
    Send-Data "ont 2"
    $r = Read-Stream -delay 1000

    # ============================================
    # STEP 1: Remove WAN configs from OLT
    #         (agar tidak bentrok dengan konfigurasi manual di Nokia)
    # ============================================
    Write-Host "=== STEP 1: REMOVE WAN-CONFIG 0 ==="
    Send-Data "no wan-config 0"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Write-Host "=== STEP 1b: REMOVE WAN-CONFIG 1 ==="
    Send-Data "no wan-config 1"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Verify no more wan-config
    Write-Host "`n=== VERIFY: SHOW RUNNING-CONFIG ONT 2 ==="
    Send-Data "show running-config"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # ============================================
    # STEP 2: Reset Nokia ONT from OLT
    # ============================================
    Write-Host "`n=== STEP 2: RESET NOKIA ONT ==="
    Send-Data "reset"
    $r = Read-Stream -delay 5000
    Write-Host $r

    # Wait for Nokia to come back
    Write-Host "`n=== WAITING 15s FOR NOKIA TO REBOOT... ==="
    Start-Sleep -Seconds 15

    Send-Data "exit"
    $r = Read-Stream -delay 1000

    # Check status after reset
    Write-Host "`n=== STEP 3: CHECK STATUS AFTER RESET ==="
    Send-Data "show ont status-info"
    $r = Read-Stream -delay 5000
    Write-Host $r

    Send-Data "show ont auth-info"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Save config
    Send-Data "end"
    $r = Read-Stream -delay 1000
    Write-Host "`n=== SAVE CONFIG ==="
    Send-Data "write"
    $r = Read-Stream -delay 5000
    Write-Host $r

    Write-Host "`n--- WAN Config Removed & ONT Reset Complete ---"
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
