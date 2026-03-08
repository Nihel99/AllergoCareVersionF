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
      const response = await axios.post('http://localhost:8000/api/admin/connexion', {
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
      {/* Bulles animées en arrière-plan */}
      <div className="absolute inset-0 overflow-hidden">
        <div className="absolute -top-40 -right-40 w-80 h-80 rounded-full opacity-20 animate-blob" style={{ backgroundColor: colors.bleu }}></div>
        <div className="absolute -bottom-40 -left-40 w-80 h-80 rounded-full opacity-20 animate-blob animation-delay-2000" style={{ backgroundColor: colors.vert }}></div>
        <div className="absolute top-40 left-40 w-60 h-60 rounded-full opacity-10 animate-blob animation-delay-4000" style={{ backgroundColor: colors.jaune }}></div>
      </div>

      <div className="relative w-full max-w-md">
        {/* Logo avec animation de fondu et rebond */}
        <div className="text-center mb-8 animate-fadeIn">
          <div className="flex justify-center mb-4">
            <div className="w-32 h-32 rounded-full overflow-hidden border-4 border-white shadow-xl transform hover:scale-110 transition-all duration-500 bg-white animate-bounce-slow">
              <img src="/logoo.png" alt="AllergoCare Logo" className="w-full h-full p-1 object-contain" 
                onError={(e) => { e.target.onerror = null; e.target.src = 'https://via.placeholder.com/128?text=AC'; }}
              />
            </div>
          </div>
          <p className="text-gray-500 animate-fadeIn animation-delay-200">Espace administrateur</p>
        </div>

        {/* Formulaire avec animation de glissement */}
        <div className="bg-white rounded-2xl shadow-2xl p-8 border border-gray-100 animate-slideUp">
          <h2 className="text-xl font-semibold text-gray-800 mb-6 flex items-center gap-2">
            <div className="w-1 h-6 rounded-full animate-pulse-slow" style={{ backgroundColor: colors.bleu }}></div>
            Connexion
          </h2>
          
          {erreur && (
            <div className="mb-6 p-4 bg-red-50 border border-red-200 rounded-xl flex items-start gap-3">
              <AlertCircle className="text-red-500 flex-shrink-0 mt-0.5" size={18} />
              <p className="text-red-600 text-sm">{erreur}</p>
            </div>
          )}

          <form onSubmit={handleLogin} className="space-y-5">
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">Email administrateur</label>
              <div className="relative group">
                <div className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 group-focus-within:text-[#50A5D5] transition-colors">
                  <Mail size={18} />
                </div>
                <input 
                  type="email" 
                  value={email} 
                  onChange={(e) => setEmail(e.target.value)}
                  className="pl-10 w-full p-3 border border-gray-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-400 focus:border-transparent transition-all duration-200"
                  style={{ borderColor: erreur ? '#FEE2E2' : '#E5E7EB' }}
                  placeholder="" 
                  required 
                />
              </div>
            </div>

            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">Mot de passe</label>
              <div className="relative group">
                <div className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 group-focus-within:text-[#50A5D5] transition-colors">
                  <Lock size={18} />
                </div>
                <input 
                  type={showPassword ? "text" : "password"} 
                  value={motDePasse} 
                  onChange={(e) => setMotDePasse(e.target.value)}
                  className="pl-10 pr-12 w-full p-3 border border-gray-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-400 focus:border-transparent transition-all duration-200"
                  style={{ borderColor: erreur ? '#FEE2E2' : '#E5E7EB' }}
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

            <button 
              type="submit" 
              disabled={loading}
              className="w-full py-3 rounded-xl text-white font-semibold flex items-center justify-center gap-2 shadow-lg hover:shadow-xl transition-all duration-300 transform hover:scale-[1.02] disabled:opacity-70 disabled:cursor-not-allowed"
              style={{ background: `linear-gradient(135deg, ${colors.vert} 0%, ${colors.bleu} 100%)` }}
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

          <div className="text-right mb-4">
            <button 
              type="button"
              onClick={() => navigate('/forgot-password')}
              className="text-sm text-blue-600 hover:text-blue-800 hover:underline transition-all"
            >
              Mot de passe oublié ?
            </button>
          </div>

          <p className="mt-6 text-center text-xs text-gray-400">
            Espace pour Administration AllergoCare
          </p>
        </div>

        <div className="text-center mt-4">
          <span className="text-xs text-gray-400 hover:text-gray-600 transition-colors">Version 2.0.0</span>
        </div>
      </div>
    </div>
  );
};

export default LoginAdmin;