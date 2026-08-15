// backend/src/config/olt-commands.js
// Daftar perintah CLI untuk OLT ZTE C320
// Karena menggunakan firmware baru (misal V2.1.0), beberapa sintaks disesuaikan di sini.

const OltCommands = {
  // Mendapatkan daftar ONU yang belum terkonfigurasi
  getUnconfigOnu: () => {
    // Pada firmware lama: 'show pon onu uncfg'
    // Pada firmware baru V2.1, biasanya menggunakan perintah yang mirip atau 'show gpon onu uncfg'
    return 'show pon onu uncfg'; 
  },
  
  // Mengecek redaman/optical power ONU
  getOpticalPower: (interface) => {
    // interface contoh: gpon-onu_1/1/1:1
    return `show pon power attenuation ${interface}`;
  },

  // Contoh struktur perintah untuk registrasi ONU
  registerOnu: (card, port, onuId, sn, type = 'ZTE-G') => {
    return [
      `interface gpon-olt_1/${card}/${port}`,
      `onu ${onuId} type ${type} sn ${sn}`,
      `exit`
    ];
  },

  // Tambahkan perintah lain seperti Create VLAN, TCONT, GEMPORT di sini
};

module.exports = OltCommands;
