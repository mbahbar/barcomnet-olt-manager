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

    Write-Host "=== MAC ADDRESS TABLE PON 2 ONT 2 ==="
    Send-Data "show mac-address-table interface pon 2 onu 2"
    $r = Read-Stream -delay 3000
    Write-Host $r

    Write-Host "`n=== CHECK OLT LOGS / ALARMS ==="
    Send-Data "show logging"
    $r = Read-Stream -delay 3000
    Write-Host $r

    Send-Data "interface pon 2"
    $r = Read-Stream -delay 1000
    
    Write-Host "`n=== ONT 2 STATUS ==="
    Send-Data "show ont status-info"
    $r = Read-Stream -delay 3000
    Write-Host $r

    Write-Host "`n=== ONT 2 RUNNING CONFIG ==="
    Send-Data "show running-config"
    $r = Read-Stream -delay 3000
    Write-Host $r

    Send-Data "end"
    $r = Read-Stream -delay 1000
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
