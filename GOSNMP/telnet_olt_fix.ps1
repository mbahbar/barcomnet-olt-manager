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
    # STEP 1: Check available types
    # ============================================
    Write-Host "=== STEP 1: CHECK AVAILABLE ONT TYPES ==="
    Send-Data "ont type-mapping vendor ALCL equipment G-0425G-H product-code 0 type ?"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # ============================================
    # STEP 2: Delete old type-mapping (hg604) for Nokia
    # ============================================
    Write-Host "`n=== STEP 2: DELETE OLD TYPE MAPPING (hg604) ==="
    Send-Data "no ont type-mapping vendor ALCL equipment G-0425G-H product-code 0"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # ============================================
    # STEP 3: Create new type-mapping Nokia -> hg804
    # ============================================
    Write-Host "`n=== STEP 3: CREATE NEW TYPE MAPPING (hg804) ==="
    Send-Data "ont type-mapping vendor ALCL equipment G-0425G-H product-code 0 type hg804"
    $r = Read-Stream -delay 2000
    Write-Host $r

    # ============================================
    # STEP 4: Go to PON 2, delete ONLY ONT 2
    # ============================================
    Send-Data "interface pon 2"
    $r = Read-Stream -delay 1000

    Write-Host "`n=== STEP 4: DELETE ONLY ONT 2 (Nokia) ==="
    Send-Data "no ont delete 2"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # ============================================
    # STEP 5: Re-register Nokia ONT as hg804
    # ============================================
    Write-Host "`n=== STEP 5: RE-ADD ONT 2 AS HG804 ==="
    Send-Data "ont add 2 ALCLfe2433f6 type hg804"
    $r = Read-Stream -delay 3000
    Write-Host $r

    # ============================================
    # STEP 6: Configure ONT 2 services
    # ============================================
    Send-Data "ont 2"
    $r = Read-Stream -delay 1000

    Write-Host "`n=== STEP 6a: DBA PROFILE ==="
    Send-Data "dba-profile binding 1"
    $r = Read-Stream -delay 1500
    Write-Host $r

    Write-Host "`n=== STEP 6b: GEMPORT ==="
    Send-Data "gemport 1 tcont 1 vlan transparent"
    $r = Read-Stream -delay 1500
    Write-Host $r

    Write-Host "`n=== STEP 6c: PORT-VLAN ALL TRANSPARENT ==="
    Send-Data "port-vlan lan1 mode transparent"
    $r = Read-Stream -delay 1000
    Write-Host $r
    Send-Data "port-vlan lan2 mode transparent"
    $r = Read-Stream -delay 1000
    Send-Data "port-vlan lan3 mode transparent"
    $r = Read-Stream -delay 1000
    Send-Data "port-vlan lan4 mode transparent"
    $r = Read-Stream -delay 1000
    Send-Data "port-vlan veip1 mode transparent"
    $r = Read-Stream -delay 1000
    $r = Read-Stream -delay 500
    Write-Host $r

    # ============================================
    # STEP 7: Try BRIDGE MODE
    # ============================================
    Write-Host "`n=== STEP 7: CONFIGURE BRIDGE MODE ==="
    Send-Data "wan-config 0 enable mode bridge type internet"
    $r = Read-Stream -delay 3000
    Write-Host "BRIDGE RESULT: $r"

    # ============================================
    # STEP 8: TR069 + Description
    # ============================================
    Write-Host "`n=== STEP 8: TR069 + DESCRIPTION ==="
    Send-Data "tr069-config url http://10.2.1.104:7547"
    $r = Read-Stream -delay 1000
    Send-Data "tr069-config username admin"
    $r = Read-Stream -delay 1000
    Send-Data "tr069-config password acsadmin12345"
    $r = Read-Stream -delay 1000
    Send-Data "ont-description nokia-bridge"
    $r = Read-Stream -delay 1000
    Write-Host $r

    Send-Data "exit"
    $r = Read-Stream -delay 1000

    # ============================================
    # STEP 9: Verify status
    # ============================================
    Write-Host "`n=== STEP 9: VERIFY ONT STATUS ==="
    Send-Data "show ont status-info"
    $r = Read-Stream -delay 4000
    Write-Host $r

    Write-Host "`n=== STEP 9b: VERIFY ONT AUTH ==="
    Send-Data "show ont auth-info"
    $r = Read-Stream -delay 4000
    Write-Host $r

    Write-Host "`n=== STEP 9c: VERIFY ONT BASIC ==="
    Send-Data "show ont basic-info"
    $r = Read-Stream -delay 4000
    Write-Host $r

    Write-Host "`n=== STEP 9d: VERIFY OPTICAL ==="
    Send-Data "show ont optical-transceiver"
    $r = Read-Stream -delay 4000
    Write-Host $r

    # ============================================
    # STEP 10: Save config
    # ============================================
    Send-Data "end"
    $r = Read-Stream -delay 1000

    Write-Host "`n=== STEP 10: SAVE CONFIG ==="
    Send-Data "write"
    $r = Read-Stream -delay 5000
    Write-Host $r

    Write-Host "`n--- Nokia ONT Fix Complete ---"
    $client.Close()

} catch {
    Write-Host "ERROR: $_"
}
