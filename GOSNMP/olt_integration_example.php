<?php
/**
 * OLT ZTE REST API Integration Client (PHP)
 * Digunakan untuk mengambil data telemetry ONU OLT ZTE dari REST API Service MikroTik.
 */

class OltApiClient {
    private $baseUrl;
    private $timeout;

    public function __construct($baseUrl = "http://192.168.98.250:8081", $timeout = 10) {
        $this->baseUrl = rtrim($baseUrl, '/');
        $this->timeout = $timeout;
    }

    /**
     * Cek status kesehatan API
     */
    public function checkHealth() {
        return $this->sendRequest('/health');
    }

    /**
     * Ambil seluruh daftar ONU pada Slot Board & PON Port tertentu
     */
    public function getPonOnus($boardId = 1, $ponId = 1) {
        return $this->sendRequest("/api/v1/board/{$boardId}/pon/{$ponId}");
    }

    /**
     * Ambil detail 1 ONU tertentu
     */
    public function getSingleOnu($boardId = 1, $ponId = 1, $onuId = 1) {
        return $this->sendRequest("/api/v1/board/{$boardId}/pon/{$ponId}/onu/{$onuId}");
    }

    /**
     * Private helper menggunakan cURL
     */
    private function sendRequest($endpoint) {
        $url = $this->baseUrl . $endpoint;
        $ch = curl_init();

        curl_setopt_array($ch, [
            CURLOPT_URL => $url,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => $this->timeout,
            CURLOPT_HTTPHEADER => [
                'Accept: application/json',
                'Content-Type: application/json'
            ]
        ]);

        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $error = curl_error($ch);
        curl_close($ch);

        if ($error) {
            return [
                'success' => false,
                'error' => "cURL Error: " . $error,
                'http_code' => $httpCode
            ];
        }

        $data = json_decode($response, true);

        return [
            'success' => ($httpCode >= 200 && $httpCode < 300),
            'http_code' => $httpCode,
            'data' => $data['data'] ?? $data,
            'raw' => $response
        ];
    }
}

// ==========================================
// CONTOH PENGGUNAAN SCRIPT DI WEB BILLING
// ==========================================

$olt = new OltApiClient("http://192.168.98.250:8081");

// 1. Cek Health
$health = $olt->checkHealth();
echo "Status API: " . ($health['success'] ? "ONLINE" : "OFFLINE") . "\n";

// 2. Ambil Data ONU Board 2 PON 3
$result = $olt->getPonOnus(2, 3);

if ($result['success']) {
    echo "Berhasil mengambil data ONU:\n";
    print_r($result['data']);
} else {
    echo "Gagal mengambil data. Status HTTP: " . $result['http_code'] . "\n";
}
