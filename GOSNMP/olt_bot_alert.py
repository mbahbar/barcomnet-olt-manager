import requests
import json
import time

# Konfigurasi REST API Service MikroTik
API_BASE_URL = "http://192.168.98.250:8081"

def check_olt_health():
    """Mengecek apakah API OLT aktif"""
    try:
        response = requests.get(f"{API_BASE_URL}/health", timeout=5)
        return response.status_code == 200
    except Exception as e:
        print(f"[ERROR] API Off: {e}")
        return False

def get_onus(board_id=2, pon_id=3):
    """Mengambil daftar modem ONU pada Board & PON tertentu"""
    try:
        url = f"{API_BASE_URL}/api/v1/board/{board_id}/pon/{pon_id}"
        res = requests.get(url, timeout=10)
        
        if res.status_code == 200:
            data = res.json().get('data', [])
            return data
        else:
            print(f"[WARN] HTTP {res.status_code}: {res.text}")
            return []
    except Exception as e:
        print(f"[ERROR] Connection Failed: {e}")
        return []

def monitor_low_power_onus(threshold_dbm=-27.0):
    """Fungsi mendeteksi ONU dengan redaman tinggi (warning)"""
    print(f"Checking ONUs with optical power lower than {threshold_dbm} dBm...")
    onus = get_onus(board_id=2, pon_id=3)
    
    warning_list = []
    for onu in onus:
        sn = onu.get('sn') or onu.get('serial_number', 'N/A')
        name = onu.get('name', 'ONU')
        rx_power = float(onu.get('rx_power', 0.0))
        
        if rx_power != 0 and rx_power < threshold_dbm:
            warning_list.append({
                'sn': sn,
                'name': name,
                'rx_power': rx_power
            })
            print(f"⚠️ [WARNING] ONU {name} ({sn}) Rx Power: {rx_power} dBm!")

    return warning_list

if __name__ == "__main__":
    if check_olt_health():
        print("✅ Connected to OLT REST API Successfully!")
        onus = get_onus(board_id=2, pon_id=3)
        print(f"Total ONUs Found: {len(onus)}")
        print(json.dumps(onus, indent=2))
    else:
        print("❌ Cannot reach OLT REST API!")
