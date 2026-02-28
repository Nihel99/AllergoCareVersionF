// config/db.js
const mongoose = require('mongoose');

const connectDB = async () => {
    try {
        // Changez ici pour correspondre à votre fichier .env
        await mongoose.connect(process.env.DATABASE); 
        console.log('✅ Connecté à MongoDB');
    } catch (error) {
        console.error('❌ Erreur de connexion:', error.message);
        process.exit(1);
    }
};
module.exports = connectDB;