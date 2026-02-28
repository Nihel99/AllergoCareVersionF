const jwt = require('jsonwebtoken');

module.exports = (req, res, next) => {
    try {
        const token = req.headers.authorization.split(' ')[1];
        if (!token) return res.status(401).json({ message: "Authentification requise" });

        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        req.user = decoded; // { id, type }

        // Vérification du rôle admin
        if (req.user.type !== 'admin') {
            return res.status(403).json({ message: "Accès refusé. Réservé à l'administrateur." });
        }
        next();
    } catch (error) {
        res.status(401).json({ message: "Token invalide ou expiré" });
    }
};