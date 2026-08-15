# ============================================
# Script 1: Coba Telnet ke Nokia ONT
# ============================================
Write-Host "========================================="
Write-Host "TEST 1: TELNET KE NOKIA ONT (192.168.1.254)"
Write-Host "========================================="

$nokiaIPs = @("192.168.1.254", "192.168.1.1")
$nokiaPorts = @(23, 22, 80, 8080, 8443)
$credentials = @(
    @{user="AdminGPON"; pass="ALC#FGU"},
    @{user="ONTUSER"; pass="SUGAR2A041"},
    @{user="admin"; pass="admin"},
    @{user="admin"; pass="1234"},
    @{user="support"; pass="theworldinyourhand"},
    @{user="root"; pass="admin"}
)

foreach ($ip in $nokiaIPs) {
    foreach ($port in $nokiaPorts) {
        Write-Host "`n--- Testing $ip : $port ---"
        try {
            $client = New-Object System.Net.Sockets.TcpClient
            $client.ReceiveTimeout = 3000
            $client.SendTimeout = 3000
            
            $ar = $client.BeginConnect($ip, $port, $null, $null)
            $success = $ar.AsyncWaitHandle.WaitOne(3000, $false)
            
            if ($success -and $client.Connected) {
                Write-Host "[OPEN] Port $port is OPEN on $ip!"
                
                if ($port -eq 23) {
                    # Try telnet login
                    $stream = $client.GetStream()
                    $buffer = New-Object byte[] 4096
                    $encoding = [System.Text.Encoding]::ASCII
                    
                    Start-Sleep -Milliseconds 3000
                    $result = ""
                    while ($stream.DataAvailable) {
                        $read = $stream.Read($buffer, 0, $buffer.Length)
                        $chunk = $encoding.GetString($buffer, 0, $read)
                        $clean = $chunk -replace '[^\x20-\x7E\r\n]', ''
                        $result += $clean
                    }
                    Write-Host "Telnet Banner: $result"
                    
                    # Try each credential
                    foreach ($cred in $credentials) {
                        Write-Host "  Trying: $($cred.user) / $($cred.pass)"
                        $bytes = $encoding.GetBytes("$($cred.user)`r`n")
                        $stream.Write($bytes, 0, $bytes.Length)
                        Start-Sleep -Milliseconds 2000
                        
                        $result = ""
                        while ($stream.DataAvailable) {
                            $read = $stream.Read($buffer, 0, $buffer.Length)
                            $chunk = $encoding.GetString($buffer, 0, $read)
                            $clean = $chunk -replace '[^\x20-\x7E\r\n]', ''
                            $result += $clean
                        }
                        Write-Host "  Response: $result"
                        
                        if ($result -match "assword") {
                            $bytes = $encoding.GetBytes("$($cred.pass)`r`n")
                            $stream.Write($bytes, 0, $bytes.Length)
                            Start-Sleep -Milliseconds 3000
                            
                            $result = ""
                            while ($stream.DataAvailable) {
                                $read = $stream.Read($buffer, 0, $buffer.Length)
                                $chunk = $encoding.GetString($buffer, 0, $read)
                                $clean = $chunk -replace '[^\x20-\x7E\r\n]', ''
                                $result += $clean
                            }
                            Write-Host "  LOGIN RESULT: $result"
                            
                            if ($result -match "#|>|\$" -and $result -notmatch "incorrect|invalid|failed|denied") {
                                Write-Host "  *** LOGIN SUCCESS! ***"
                            }
                        }
                        
                        # Reconnect for next attempt
                        $client.Close()
                        Start-Sleep -Milliseconds 1000
                        $client = New-Object System.Net.Sockets.TcpClient
                        $client.ReceiveTimeout = 3000
                        $ar = $client.BeginConnect($ip, $port, $null, $null)
                        $success = $ar.AsyncWaitHandle.WaitOne(3000, $false)
                        if (-not ($success -and $client.Connected)) { break }
                        $stream = $client.GetStream()
                        Start-Sleep -Milliseconds 2000
                        # Clear banner
                        while ($stream.DataAvailable) {
                            $stream.Read($buffer, 0, $buffer.Length) | Out-Null
                        }
                    }
                }
                $client.Close()
            } else {
                Write-Host "[CLOSED] Port $port is closed on $ip"
            }
        } catch {
            Write-Host "[ERROR] $ip : $port - $_"
        }
    }
}

# ============================================
# TEST 2: Try hidden URLs on Nokia web GUI
# ============================================
Write-Host "`n========================================="
Write-Host "TEST 2: HIDDEN URLS ON NOKIA WEB GUI"
Write-Host "========================================="

$hiddenPaths = @(
    "/su.html",
    "/web/login",
    "/main.html", 
    "/cgi-bin/backup.cgi",
    "/cgi-bin/config_backup.cgi",
    "/api/v1/session",
    "/cgi/cgi_logout.js",
    "/restore.html"
)

foreach ($ip in $nokiaIPs) {
    foreach ($path in $hiddenPaths) {
        $url = "http://${ip}${path}"
        Write-Host "`nTrying: $url"
        try {
            $response = Invoke-WebRequest -Uri $url -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
            Write-Host "  [HTTP $($response.StatusCode)] Content Length: $($response.Content.Length)"
            if ($response.Content.Length -lt 2000) {
                Write-Host "  Content: $($response.Content.Substring(0, [Math]::Min(500, $response.Content.Length)))"
            } else {
                Write-Host "  Content (first 500 chars): $($response.Content.Substring(0, 500))"
            }
        } catch {
            $status = ""
            if ($_.Exception.Response) {
                $status = [int]$_.Exception.Response.StatusCode
            }
            Write-Host "  [FAILED] HTTP $status - $($_.Exception.Message.Substring(0, [Math]::Min(100, $_.Exception.Message.Length)))"
        }
    }
}

Write-Host "`n--- Nokia ONT Probe Complete ---"
