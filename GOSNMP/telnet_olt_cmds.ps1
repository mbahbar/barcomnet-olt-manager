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

    Write-Host "=== CHECK ONT COMMANDS ==="
    Send-Data "?"
    $r = Read-Stream -delay 3000
    Write-Host $r

    Send-Data "exit"
    $r = Read-Stream -delay 1000
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
