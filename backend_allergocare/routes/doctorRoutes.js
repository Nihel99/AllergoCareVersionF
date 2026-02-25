const express = require('express');
const router = express.Router();
const Doctor = require('../models/Doctors');

// GET all doctors
router.get('/all', async (req, res) => {
    try {
        const doctors = await Doctor.find();
        res.json(doctors);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

module.exports = router;