const { Client } = require('ssh2');

class OltSSHService {
  constructor(host, port = 22, username, password) {
    this.host = host;
    this.port = port;
    this.username = username;
    this.password = password;
  }

  // Menjalankan command dan mengambil output-nya
  executeCommand(command) {
    return new Promise((resolve, reject) => {
      const conn = new Client();
      let output = '';

      conn.on('ready', () => {
        conn.shell((err, stream) => {
          if (err) {
            conn.end();
            return reject(err);
          }
          
          let resolved = false;
          const finish = () => {
            if (!resolved) {
              resolved = true;
              conn.end();
              resolve(output);
            }
          };

          stream.on('close', () => {
            finish();
          }).on('data', (data) => {
            const text = data.toString('utf8');
            output += text;
            
            // Jika ada prompt '--More--', kita kirim spasi
            if (output.includes('--More--')) {
              stream.write(' ');
              output = output.replace('--More--', '');
            }
            
            // Handle jika `enable` minta password
            if (text.trim().endsWith('Password:')) {
                stream.write('zxr10\n'); // password default enable ZTE
            }

            // Fallback resolver: if it ends with `#` and contains the last command line
            const lines = command.trim().split('\n').filter(l => l.trim() !== '');
            const lastLine = lines.length > 0 ? lines[lines.length - 1].trim() : '';
            
            if (text.trim().endsWith('#') && lastLine && output.includes(lastLine)) {
                // Beri sedikit waktu untuk memastikan buffer data tuntas
                setTimeout(finish, 1000);
            }
          });

          // Kirim perintah dan dua kali exit untuk memastikan logout dari config maupun enable
          stream.write(`enable\n${command}\nexit\nexit\nexit\n`);
        });
      }).on('error', (err) => {
        reject(err);
      }).connect({
        host: this.host,
        port: this.port,
        username: this.username,
        password: this.password,
        readyTimeout: 10000,
        debug: (msg) => console.log('[SSH DEBUG]', msg),
        algorithms: {
          kex: [
            'diffie-hellman-group1-sha1',
            'diffie-hellman-group14-sha1',
            'diffie-hellman-group-exchange-sha1',
            'diffie-hellman-group-exchange-sha256'
          ],
          serverHostKey: ['ssh-rsa', 'ssh-dss'],
          cipher: ['aes128-cbc', 'aes192-cbc', 'aes256-cbc', '3des-cbc']
        }
      });
    });
  }
}

module.exports = OltSSHService;
