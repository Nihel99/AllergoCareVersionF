require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');
const path = require('path');

// Connexion à MongoDB
connectDB();

const app = express();

// Configuration CORS
app.use(cors({
    origin: '*',
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization', 'Accept']
}));

// Middleware pour parser le JSON
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Servir les fichiers statiques (images)
app.use('/images', express.static('images'));
app.use('/uploads', express.static('uploads'));

// Routes
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/magasin', require('./routes/magasinRoutes'));
app.use('/api/admin', require('./routes/adminRoutes'));
app.use('/api/posts', require('./routes/postRoutes'));
app.use('/api/medecin', require('./routes/medecinRoutes')); // ✅ AJOUT : routes pour les médecins
app.use('/api/personne-allergique', require('./routes/personneAllergiqueRoutes')); // ✅ AJOUT : routes pour les personnes allergiques

// Route de test
app.get('/', (req, res) => {
    res.json({ 
        message: 'API AllergoCare en ligne',
        database: 'MongoDB Atlas',
        status: 'OK'
    });
});

const PORT = 8000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Serveur Node.js accessible sur http://localhost:${PORT}`);
  console.log(`Serveur Node.js accessible sur http://127.0.0.1:${PORT}`);
});