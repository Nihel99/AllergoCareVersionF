const Product = require('../models/Product');

exports.addProduct = async (req, res) => {
    try {
        const { nom, description, categories, magasinId } = req.body;
        
        const newProduct = new Product({
            nom,
            description,
            categories,
            magasinId
        });

        await newProduct.save();
        res.status(201).json({ success: true, message: "Produit publié avec succès !" });
    } catch (error) {
        res.status(500).json({ success: false, message: "Erreur lors de l'ajout", error: error.message });
    }
};

exports.getProducts = async (req, res) => {
    try {
        const products = await Product.find().populate('magasinId', 'nom nomBoutique');
        res.status(200).json(products);
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
};