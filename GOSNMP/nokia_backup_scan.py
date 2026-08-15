import urllib.request
import urllib.error
import base64
import time

ont_ip = "192.168.1.254"
user = "userAdmin"
password = "W-dk5pPPrh"

urls = [
    f"http://{ont_ip}/dl_cfg_file.cgi",
    f"http://{ont_ip}/cfg_bak.cgi",
    f"http://{ont_ip}/cgi-bin/download.cgi",
    f"http://{ont_ip}/download_config.cgi",
    f"http://{ont_ip}/maintenance/backup-and-restore/backup",
    f"http://{ont_ip}/api/config/backup",
    f"http://{ont_ip}/backup_config.conf",
    f"http://{ont_ip}/config.xml",
    f"http://{ont_ip}/romfile.cfg",
    f"http://{ont_ip}/cgi-bin/sysconf.cgi?page=ajax.asp&action=save_config",
]

def login_and_get():
    print("Trying direct access with Basic Auth...")
    auth_str = f"{user}:{password}"
    b64_auth = base64.b64encode(auth_str.encode('ascii')).decode('ascii')
    
    for url in urls:
        try:
            req = urllib.request.Request(url)
            req.add_header("Authorization", f"Basic {b64_auth}")
            response = urllib.request.urlopen(req, timeout=3)
            data = response.read()
            if response.status == 200 and len(data) > 1000:
                print(f"[SUCCESS] Found config at {url}")
                with open("d:/GOSNMP/nokia_config.cfg", "wb") as f:
                    f.write(data)
                return True
            else:
                print(f"[FAILED] {url} - Status: {response.status} Size: {len(data)}")
        except urllib.error.HTTPError as e:
            print(f"[ERROR] {url} - HTTP {e.code}")
        except Exception as e:
            print(f"[ERROR] {url} - {str(e)}")

    print("\nTrying without auth (open endpoints)...")
    for url in urls:
        try:
            req = urllib.request.Request(url)
            response = urllib.request.urlopen(req, timeout=3)
            data = response.read()
            if response.status == 200 and len(data) > 1000:
                print(f"[SUCCESS] Found config at {url}")
                with open("d:/GOSNMP/nokia_config.cfg", "wb") as f:
                    f.write(data)
                return True
        except Exception as e:
            pass

login_and_get()
print("Scan completed.")
