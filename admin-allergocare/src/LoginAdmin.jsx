import React, { useState } from 'react';
import axios from 'axios';
import { useNavigate } from 'react-router-dom';
import { Mail, Lock, LogIn, AlertCircle, Eye, EyeOff } from 'lucide-react';

const LoginAdmin = () => {
  const [email, setEmail] = useState('');
  const [motDePasse, setMotDePasse] = useState('');
  const [erreur, setErreur] = useState('');
  const [loading, setLoading] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const navigate = useNavigate();

  // Palette de couleurs
  const colors = {
    vert: '#4CAF86',
    bleu: '#50A5D5',
    jaune: '#FBD85C'
  };

  const handleLogin = async (e) => {
    e.preventDefault();
    setLoading(true);
    setErreur('');
    
    try {
      const response = await axios.post('http://localhost:8000/api/auth/connexion-admin', {
        email,
        motDePasse
      });
      
      localStorage.setItem('token', response.data.token);
      navigate('/admin/dashboard');
    } catch (err) {
      setErreur(err.response?.data?.message || "Email ou mot de passe incorrect");
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 to-gray-100 flex items-center justify-center p-4 relative overflow-hidden">
      {/* Cercles décoratifs animés */}
      <div className="absolute inset-0 overflow-hidden">
        <div 
          className="absolute -top-40 -right-40 w-80 h-80 rounded-full opacity-20 animate-blob"
          style={{ backgroundColor: colors.bleu }}
        ></div>
        <div 
          className="absolute -bottom-40 -left-40 w-80 h-80 rounded-full opacity-20 animate-blob animation-delay-2000"
          style={{ backgroundColor: colors.vert }}
        ></div>
        <div 
          className="absolute top-40 left-40 w-60 h-60 rounded-full opacity-10 animate-blob animation-delay-4000"
          style={{ backgroundColor: colors.jaune }}
        ></div>
      </div>

      {/* Carte de connexion */}
      <div className="relative w-full max-w-md">
        {/* Logo en cercle */}
        <div className="text-center mb-8">
          <div className="flex justify-center mb-4">
            {/* Conteneur circulaire pour le logo */}
            <div className="w-32 h-32 rounded-full overflow-hidden border-4 border-white shadow-xl transform hover:scale-105 transition-transform duration-300 bg-white"
                 style={{ 
                   boxShadow: `0 20px 30px -5px ${colors.bleu}40`
                 }}>
              <img 
                src="../src/assets/alergo1.png" 
                alt="AllergoCare Logo" 
                // image réduite avec padding et contain
                className="w-full h-full p-1 object-contain" 
                onError={(e) => {
                  e.target.onerror = null;
                  e.target.src = 'https://via.placeholder.com/128?text=AC';
                }}
              />
            </div>
          </div>
          <p className="text-gray-500">Espace administrateur</p>
        </div>

        {/* Carte de formulaire */}
        <div className="bg-white rounded-2xl shadow-2xl p-8 border border-gray-100">
          <h2 className="text-xl font-semibold text-gray-800 mb-6 flex items-center gap-2">
            <div className="w-1 h-6 rounded-full" style={{ backgroundColor: colors.bleu }}></div>
            Connexion
          </h2>
          
          {/* Message d'erreur */}
          {erreur && (
            <div className="mb-6 p-4 bg-red-50 border border-red-200 rounded-xl flex items-start gap-3">
              <AlertCircle className="text-red-500 flex-shrink-0 mt-0.5" size={18} />
              <p className="text-red-600 text-sm">{erreur}</p>
            </div>
          )}

          <form onSubmit={handleLogin} className="space-y-5">
            {/* Champ Email */}
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Email administrateur
              </label>
              <div className="relative group">
                <div className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 group-focus-within:text-[#50A5D5] transition-colors">
                  <Mail size={18} />
                </div>
                <input
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  className="pl-10 w-full p-3 border border-gray-200 rounded-xl focus:outline-none focus:ring-2 transition-all"
                  style={{ 
                    borderColor: erreur ? '#FEE2E2' : '#E5E7EB'
                  }}
                  onFocus={(e) => e.target.style.borderColor = colors.bleu}
                  onBlur={(e) => e.target.style.borderColor = '#E5E7EB'}
                  placeholder="admin@allergocare.com"
                  required
                />
              </div>
            </div>

            {/* Champ Mot de passe */}
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Mot de passe
              </label>
              <div className="relative group">
                <div className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 group-focus-within:text-[#50A5D5] transition-colors">
                  <Lock size={18} />
                </div>
                <input
                  type={showPassword ? "text" : "password"}
                  value={motDePasse}
                  onChange={(e) => setMotDePasse(e.target.value)}
                  className="pl-10 pr-12 w-full p-3 border border-gray-200 rounded-xl focus:outline-none focus:ring-2 transition-all"
                  style={{ 
                    borderColor: erreur ? '#FEE2E2' : '#E5E7EB'
                  }}
                  onFocus={(e) => e.target.style.borderColor = colors.bleu}
                  onBlur={(e) => e.target.style.borderColor = '#E5E7EB'}
                  placeholder="••••••••"
                  required
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute right-3 top-1/2 transform -translate-y-1/2 text-gray-400 hover:text-gray-600 transition-colors"
                >
                  {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </div>
            </div>

            {/* Bouton de connexion */}
            <button
              type="submit"
              disabled={loading}
              className="w-full py-3 rounded-xl text-white font-semibold flex items-center justify-center gap-2 shadow-lg hover:shadow-xl transition-all duration-300 transform hover:scale-[1.02] disabled:opacity-70 disabled:cursor-not-allowed"
              style={{ 
                background: `linear-gradient(135deg, ${colors.vert} 0%, ${colors.bleu} 100%)`
              }}
            >
              {loading ? (
                <>
                  <div className="animate-spin rounded-full h-5 w-5 border-2 border-white border-t-transparent"></div>
                  <span>Connexion en cours...</span>
                </>
              ) : (
                <>
                  <LogIn size={18} />
                  <span>Se connecter</span>
                </>
              )}
            </button>
          </form>

          {/* Pied de page */}
          <p className="mt-6 text-center text-xs text-gray-400">
            Espace sécurisé • Administration AllergoCare
          </p>
        </div>

        {/* Badge de version */}
        <div className="text-center mt-4">
          <span className="text-xs text-gray-400">Version 2.0.0</span>
        </div>
      </div>

      <style jsx>{`
        @keyframes blob {
          0% { transform: translate(0px, 0px) scale(1); }
          33% { transform: translate(30px, -50px) scale(1.1); }
          66% { transform: translate(-20px, 20px) scale(0.9); }
          100% { transform: translate(0px, 0px) scale(1); }
        }
        .animate-blob {
          animation: blob 7s infinite;
        }
        .animation-delay-2000 {
          animation-delay: 2s;
        }
        .animation-delay-4000 {
          animation-delay: 4s;
        }
      `}</style>
    </div>
  );
};

export default LoginAdmin;