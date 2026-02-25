const mongoose = require('mongoose');

const DoctorSchema = new mongoose.Schema({
    fullName: { type: String, required: true },
    specialty: { type: String, required: true },
    city: { type: String, required: true },
    phone: String,
    image: String // URL de la photo
});

module.exports = mongoose.model('Doctor', DoctorSchema);