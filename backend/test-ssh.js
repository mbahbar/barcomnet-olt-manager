const OltSSHService = require('./src/services/olt-ssh');

async function testConnection() {
  console.log("Connecting to OLT 136.1.1.100...");
  const olt = new OltSSHService('136.1.1.100', 22, 'zte', 'zte');
  
  try {
    const result = await olt.executeCommand('show pon onu uncfg');
    console.log("Result from OLT:");
    console.log(result);
  } catch (error) {
    console.error("Failed to connect or execute command:", error);
  }
}

testConnection();
