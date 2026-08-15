const OltSSHService = require('../services/olt-ssh');
const OltCommands = require('../config/olt-commands');

exports.getUnconfiguredOnu = async (req, res) => {
  // Dalam kasus riil, IP, User, dan Pass ini diambil dari Database (Prisma) berdasarkan ID OLT yang dipilih di Frontend.
  // Untuk sementara, kita langsung *hardcode* ke IP OLT ZTE C320 Anda.
  const host = '136.1.1.100';
  const username = 'zte';
  const password = 'zte';

  try {
    const olt = new OltSSHService(host, 22, username, password);
    const command = OltCommands.getUnconfigOnu();
    
    // Kirim event lewat socket io bahwa kita sedang mencoba koneksi
    if (req.io) {
      req.io.emit('olt-status', { message: 'Menghubungi OLT untuk mencari ONU baru...' });
    }

    const output = await olt.executeCommand(command);
    
    // Proses parsing sederhana dari text output ke array object
    // Contoh output ZTE: gpon-onu_1/1/1:1   ZTEGC8700ACD   unknown
    const lines = output.split('\n');
    let unconfiguredList = [];
    
    lines.forEach(line => {
      if (line.includes('gpon-onu_') || line.includes('gpon-olt_')) {
        const parts = line.trim().split(/\s+/);
        if (parts.length >= 3) {
          unconfiguredList.push({
            interface: parts[0],
            model: parts[1],
            sn: parts[2],
            password: parts[3] || 'N/A'
          });
        }
      }
    });

    if (req.io) {
      req.io.emit('olt-status', { message: `Selesai! Ditemukan ${unconfiguredList.length} ONU yang belum terkonfigurasi.` });
    }

    res.json({
      success: true,
      data: unconfiguredList,
      rawOutput: output
    });

  } catch (error) {
    console.error(error);
    req.io.emit('olt-error', { message: 'Terjadi kesalahan saat mencari unconfigured ONU.' });
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.registerOnu = async (req, res) => {
  const { interface: intf, model, sn, onuId, name, tcont, vlan, onuType } = req.body;
  
  if (!intf || !sn || !onuId || !name || !tcont || !vlan) {
    return res.status(400).json({ success: false, message: 'Data registrasi tidak lengkap' });
  }

  const finalOnuType = onuType || 'HUAWEI';
  req.io.emit('olt-status', { message: `Memulai proses registrasi ONU ${name} di index ${onuId}...` });

  try {
    // 1. Eksekusi Command Registrasi
    const registerCommand = `
configure terminal
interface ${intf}
onu ${onuId} type ${finalOnuType} sn ${sn}
exit
interface gpon-onu_${intf.split('_')[1]}:${onuId}
name ${name}
tcont 1 name T1 profile ${tcont}
gemport 1 name G1 tcont 1
exit
pon-onu-mng gpon-onu_${intf.split('_')[1]}:${onuId}
service HSI gemport 1 vlan ${vlan}
vlan port eth_0/1 mode tag vlan ${vlan}
exit
exit
`;
    
    const olt = new OltSSHService('136.1.1.100', 22, 'zte', 'zte');
    const rawOutput = await olt.executeCommand(registerCommand);

    // Kita anggap sukses jika tidak ada error 'Invalid input' dsb
    // Di sistem real kita perlu parse response, tapi untuk MVP kita return success
    req.io.emit('olt-status', { message: `Registrasi ONU ${name} berhasil dilakukan.` });
    
    res.json({
      success: true,
      message: 'ONU Berhasil diregistrasi',
      rawOutput
    });
    
  } catch (error) {
    console.error(error);
    req.io.emit('olt-error', { message: `Gagal meregistrasi ONU: ${error.message}` });
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.getActiveOnu = async (req, res) => {
    try {
      const command = `show gpon onu state`;
      const olt = new OltSSHService('136.1.1.100', 22, 'zte', 'zte');
      const rawOutput = await olt.executeCommand(command);

      /* Parsing logic for ZTE C320 V2.1 "show gpon onu state":
         OnuIndex   Admin State  OMCC State  Phase State  Channel    
         --------------------------------------------------------------
         1/2/3:1     enable       disable     DyingGasp    1(GPON)
         1/2/3:2     enable       enable      working      1(GPON)
      */
      const lines = rawOutput.split('\n');
      const onus = [];
      
      lines.forEach(line => {
        const parts = line.trim().split(/\s+/);
        // Kita cek apakah parts[0] merupakan format index seperti 1/2/3:1
        if (parts.length >= 4 && parts[0].includes(':') && parts[0].split('/').length === 3) {
          onus.push({
            onuIndex: 'gpon-onu_' + parts[0], // tambahkan prefix gpon-onu_
            adminState: parts[1],
            omccState: parts[2],
            oamState: '-', // OAM state sometimes merged or not present in simple state
            status: parts[3] // Phase state, usually 'working' or 'DyingGasp'
          });
        }
      });

      res.json({ success: true, data: onus });

    } catch (error) {
      console.error(error);
      res.status(500).json({ success: false, message: error.message });
    }
  };

exports.deleteOnu = async (req, res) => {
    const { onuIndex } = req.body; // e.g. gpon-onu_1/2/1:1
    if (!onuIndex) return res.status(400).json({ success: false, message: 'onuIndex diperlukan' });

    try {
      req.io.emit('olt-status', { message: `Menghapus ONU ${onuIndex}...` });
      
      // Parse interface and ID, e.g. from gpon-onu_1/2/1:1 -> gpon-olt_1/2/1 and 1
      const interfacePart = onuIndex.split(':')[0].replace('gpon-onu_', 'gpon-olt_');
      const idPart = onuIndex.split(':')[1];

      const command = `
configure terminal
interface ${interfacePart}
no onu ${idPart}
exit
exit
`;
      const olt = new OltSSHService('136.1.1.100', 22, 'zte', 'zte');
      const rawOutput = await olt.executeCommand(command);

      req.io.emit('olt-status', { message: `Berhasil menghapus ONU ${onuIndex}.` });
      res.json({ success: true, message: 'ONU Berhasil dihapus' });

    } catch (error) {
      console.error(error);
      req.io.emit('olt-error', { message: `Gagal menghapus ONU: ${error.message}` });
      res.status(500).json({ success: false, message: error.message });
    }
  };

exports.editOnu = async (req, res) => {
  const { onuIndex, tcont, vlan } = req.body;
  if (!onuIndex || !tcont || !vlan) {
    return res.status(400).json({ success: false, message: 'Data tidak lengkap. Diperlukan onuIndex, tcont, dan vlan' });
  }

  req.io.emit('olt-status', { message: `Menyimpan profil baru untuk ONU ${onuIndex}...` });

  try {
    const editCommand = `
configure terminal
pon-onu-mng ${onuIndex}
no service HSI
service HSI gemport 1 vlan ${vlan}
vlan port eth_0/1 mode tag vlan ${vlan}
exit
interface ${onuIndex}
tcont 1 name T1 profile ${tcont}
exit
exit
`;
    const olt = new OltSSHService('136.1.1.100', 22, 'zte', 'zte');
    const rawOutput = await olt.executeCommand(editCommand);

    req.io.emit('olt-status', { message: `Berhasil mengupdate profil ONU ${onuIndex}.` });
    res.json({ success: true, message: 'ONU Berhasil diupdate', rawOutput });

  } catch (error) {
    console.error(error);
    req.io.emit('olt-error', { message: `Gagal mengupdate ONU: ${error.message}` });
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.getProfiles = async (req, res) => {
    try {
      const olt = new OltSSHService('136.1.1.100', 22, 'zte', 'zte');
      
      // 1. Ambil TCONT Profiles
      const rawTcont = await olt.executeCommand('show gpon profile tcont');
      const tcontLines = rawTcont.split('\n');
      const tconts = [];
      let currentTcontName = null;

      tcontLines.forEach(line => {
        const str = line.trim();
        if (str.startsWith('Profile name')) {
          // Profile name :default ATAU Profile name  :default
          const parts = str.split(':');
          if (parts.length > 1) {
            currentTcontName = parts[1].trim();
          }
        } else if (currentTcontName && /^\d+/.test(str)) {
          // 1              10000       0           0           N/A         N/A
          const parts = str.split(/\s+/);
          if (parts.length >= 4) {
            tconts.push({
              name: currentTcontName,
              type: parts[0],
              fbw: parts[1],
              abw: parts[2],
              mbw: parts[3]
            });
            currentTcontName = null;
          }
        }
      });

      // 2. Ambil GEMPORT/Traffic Profiles
      const rawTraffic = await olt.executeCommand('show gpon profile traffic');
      const trafficLines = rawTraffic.split('\n');
      const traffics = [];
      let currentTrafficName = null;

      trafficLines.forEach(line => {
        const str = line.trim();
        if (str.startsWith('Profile name')) {
          const parts = str.split(':');
          if (parts.length > 1) {
            currentTrafficName = parts[1].trim();
          }
        } else if (currentTrafficName && /^\d+/.test(str)) {
          // 9953280             9953280             default             default
          const parts = str.split(/\s+/);
          if (parts.length >= 2) {
            traffics.push({
              name: currentTrafficName,
              sir: parts[0],
              pir: parts[1]
            });
            currentTrafficName = null;
          }
        }
      });

      res.json({
        success: true,
        data: {
          tcont: tconts,
          traffic: traffics
        }
      });

    } catch (error) {
      console.error(error);
      res.status(500).json({ success: false, message: error.message });
    }
  };
