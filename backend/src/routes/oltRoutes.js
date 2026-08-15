const express = require('express');
const router = express.Router();
const oltController = require('../controllers/oltController');

// Route untuk mencari ONU yang belum dikonfigurasi
router.get('/unconfig-onu', oltController.getUnconfiguredOnu);

// Route untuk meregistrasi ONU
router.post('/register-onu', oltController.registerOnu);

// Route untuk melihat ONU yang sudah aktif
router.get('/active-onu', oltController.getActiveOnu);

// Route untuk menghapus ONU aktif
router.delete('/onu', oltController.deleteOnu);

// Route untuk mengedit ONU aktif
router.put('/onu', oltController.editOnu);

// Route untuk manajemen profil global (TCONT & GEMPORT)
router.get('/profiles', oltController.getProfiles);

module.exports = router;
