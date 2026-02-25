const nodemailer = require("nodemailer");

const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: process.env.EMAIL_USER, // Ton email dans .env
    pass: process.env.EMAIL_PASS, // Ton mot de passe d'application dans .env
  },
});

module.exports = transporter;