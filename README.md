# BARCOMNET OLT MANAGEMENT

Sistem Network Management System (NMS) berbasis Web untuk mengelola perangkat OLT ZTE C320/C300 secara *on-premise*. Aplikasi ini dibuat dengan menggunakan Node.js (Express) untuk Backend dan Vue 3 untuk Frontend.

## Fitur Utama
- **Multi-OLT Support:** Kelola beberapa OLT dari satu *dashboard*.
- **Manajemen ONU:** Add, Delete, ubah SN, VLAN, dan TCONT.
- **Auto-Discovery:** Mendeteksi *unconfigured ONU* secara otomatis.
- **Real-Time Notification:** Menggunakan WebSocket dan RabbitMQ untuk *push notification* status operasional ke *frontend*.

## Persyaratan Sistem (Debian / Ubuntu)
- Node.js v18+
- RabbitMQ Server
- Database (SQLite/MySQL)

## Cara Instalasi di Server Ubuntu / Debian

1. **Install Node.js & RabbitMQ**
   ```bash
   curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
   sudo apt-get install -y nodejs
   sudo apt-get install -y rabbitmq-server
   sudo systemctl enable rabbitmq-server
   sudo systemctl start rabbitmq-server
   ```

2. **Clone Repository**
   ```bash
   git clone <URL_GITHUB_ANDA>
   cd barcomnet-olt-management
   ```

3. **Setup Backend**
   ```bash
   cd backend
   npm install
   npx prisma db push
   npm start
   ```

4. **Setup Frontend**
   ```bash
   cd ../frontend
   npm install
   npm run build
   # Serve folder /dist menggunakan Nginx atau serve PM2
   ```

## Lisensi
Hak Cipta (c) BARCOMNET
