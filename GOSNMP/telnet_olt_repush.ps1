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

    # First check if Nokia is back online
    Write-Host "=== CHECK NOKIA STATUS ==="
    Send-Data "show ont status-info"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Enter ONT 2 config
    Send-Data "ont 2"
    $r = Read-Stream -delay 1000

    # Push WAN config back - try PPPoE on VLAN 100
    Write-Host "`n=== PUSH WAN CONFIG: PPPOE VLAN 100 ==="
    Send-Data "wan-config 0 enable mode route type internet vlan enable 100 0 lan-port-map 1-4 pppoe username remote password remote"
    $r = Read-Stream -delay 3000
    Write-Host "RESULT: $r"

    # Reset ONT to force re-process
    Write-Host "`n=== RESET NOKIA ONT ==="
    Send-Data "reset"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # Wait 30 seconds for Nokia to come back and process WAN config
    Write-Host "`n=== WAITING 30s FOR NOKIA TO PROCESS... ==="
    Start-Sleep -Seconds 30

    # Check statistics to see if any traffic is flowing
    Send-Data "exit"
    $r = Read-Stream -delay 1000

    Write-Host "`n=== CHECK ONT STATUS AFTER RESET ==="
    Send-Data "show ont status-info"
    $r = Read-Stream -delay 5000
    Write-Host $r

    # Check statistics
    Write-Host "`n=== CHECK ONT STATISTICS ==="
    Send-Data "show ont statistics ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    Send-Data "show ont statistics 2"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # Save
    Send-Data "end"
    $r = Read-Stream -delay 1000
    Send-Data "write"
    $r = Read-Stream -delay 5000
    Write-Host $r

    Write-Host "`n--- WAN Re-push Complete ---"
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
