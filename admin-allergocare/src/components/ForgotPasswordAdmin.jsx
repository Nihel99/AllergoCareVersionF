import React, { useState } from 'react';
import axios from 'axios';
import { useNavigate } from 'react-router-dom';
import { Mail, Lock, ArrowLeft, CheckCircle, KeyRound, Send, AlertCircle, Eye, EyeOff } from 'lucide-react';

const ForgotPasswordAdmin = () => {
  const [step, setStep] = useState(1);
  const [email, setEmail] = useState('');
  const [code, setCode] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);
  const navigate = useNavigate();

  const colors = {
    vert: '#4CAF86',
    bleu: '#50A5D5',
    jaune: '#FBD85C'
  };

  const handleSendCode = async (e) => {
    e.preventDefault();
    
    if (!email) {
      setError("❌ Veuillez entrer votre email");
      return;
    }
    
    setLoading(true);
    setError('');
    setMessage('');
    
    try {
      console.log("📤 Envoi du code pour:", email);
      
      const response = await axios.post('http://localhost:8000/api/admin/mot-de-passe-oublie', 
        { email },
        { timeout: 10000 }
      );
      
      console.log("✅ Réponse reçue:", response.data);
      
      if (response.data.succes) {
        setMessage('✅ Code de vérification envoyé');
        setTimeout(() => setStep(2), 1500);
      }
    } catch (err) {
      console.error("❌ Erreur:", err);
      
      if (err.code === 'ECONNABORTED') {
        setError("❌ Délai d'attente dépassé. Vérifiez que le serveur est en marche.");
      } else if (err.response) {
        if (err.response.status === 404) {
          setError("❌ Aucun compte administrateur trouvé avec cet email");
        } else {
          setError(err.response.data?.message || "❌ Erreur lors de l'envoi");
        }
      } else if (err.request) {
        setError("❌ Serveur inaccessible. Vérifiez qu'il est en marche sur http://localhost:8000");
      } else {
        setError("❌ Erreur: " + err.message);
      }
    } finally {
      setLoading(false);
    }
  };

  const handleVerifyCode = async (e) => {
    e.preventDefault();
    
    if (code.length !== 6) {
      setError("❌ Le code doit contenir 6 chiffres");
      return;
    }
    
    setLoading(true);
    setError('');
    setMessage('');
    
    try {
      console.log("🔍 Vérification du code:", code);
      console.log("📧 Pour l'email:", email);
      
      const response = await axios.post('http://localhost:8000/api/admin/verifier-code', 
        { email, codeOTP: code },
        { timeout: 10000 }
      );
      
      console.log("✅ Réponse reçue:", response.data);
      
      if (response.data.succes) {
        setMessage('✅ Code vérifié avec succès');
        setTimeout(() => setStep(3), 1500);
      }
    } catch (err) {
      console.error("❌ Erreur:", err);
      
      if (err.code === 'ECONNABORTED') {
        setError("❌ Délai d'attente dépassé. Vérifiez le serveur.");
      } else if (err.response) {
        if (err.response.status === 400) {
          setError(err.response.data?.message || "❌ Code invalide ou expiré");
        } else if (err.response.status === 404) {
          setError("❌ Administrateur non trouvé");
        } else {
          setError("❌ Erreur de vérification");
        }
      } else if (err.request) {
        setError("❌ Serveur ne répond pas. Vérifiez qu'il est en marche.");
      } else {
        setError("❌ Erreur: " + err.message);
      }
    } finally {
      setLoading(false);
    }
  };

  const handleResetPassword = async (e) => {
    e.preventDefault();
    
    if (newPassword !== confirmPassword) {
      setError("❌ Les mots de passe ne correspondent pas");
      return;
    }
    
    if (newPassword.length < 6) {
      setError("❌ Le mot de passe doit contenir au moins 6 caractères");
      return;
    }
    
    setLoading(true);
    setError('');
    setMessage('');
    
    try {
      console.log("🔑 Réinitialisation du mot de passe");
      
      const response = await axios.post('http://localhost:8000/api/admin/reinitialiser-mot-de-passe', {
        email, 
        codeOTP: code, 
        nouveauMotDePasse: newPassword
      }, { timeout: 10000 });
      
      console.log("✅ Réponse reçue:", response.data);
      
      if (response.data.succes) {
        setMessage('✅ Mot de passe réinitialisé avec succès !');
        setTimeout(() => navigate('/'), 2000);
      }
    } catch (err) {
      console.error("❌ Erreur:", err);
      
      if (err.code === 'ECONNABORTED') {
        setError("❌ Délai d'attente dépassé");
      } else if (err.response) {
        setError(err.response.data?.message || "❌ Erreur lors de la réinitialisation");
      } else if (err.request) {
        setError("❌ Serveur ne répond pas");
      } else {
        setError("❌ Erreur: " + err.message);
      }
    } finally {
      setLoading(false);
    }
  };

  const handleResendCode = async () => {
    setCode('');
    await handleSendCode(new Event('submit'));
  };

  const getStepTitle = () => {
    switch(step) {
      case 1: return "Réinitialisation";
      case 2: return "Vérification";
      case 3: return "Nouveau mot de passe";
      default: return "Mot de passe oublié";
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 to-gray-100 flex items-center justify-center p-4 relative overflow-hidden">
      {/* Bulles en arrière-plan */}
      <div className="absolute inset-0 overflow-hidden">
        <div className="absolute -top-40 -right-40 w-80 h-80 rounded-full opacity-20" style={{ backgroundColor: colors.bleu }}></div>
        <div className="absolute -bottom-40 -left-40 w-80 h-80 rounded-full opacity-20" style={{ backgroundColor: colors.vert }}></div>
        <div className="absolute top-40 left-40 w-60 h-60 rounded-full opacity-10" style={{ backgroundColor: colors.jaune }}></div>
      </div>

      <div className="relative w-full max-w-md">
        <div className="bg-white rounded-2xl shadow-2xl p-8 border border-gray-100">
          
          {/* Bouton retour */}
          <button 
            onClick={() => navigate('/')} 
            className="flex items-center gap-2 text-gray-500 hover:text-gray-700 transition-colors mb-6"
          >
            <ArrowLeft size={18} />
            <span className="text-sm">Retour</span>
          </button>

          {/* Titre */}
          <h2 className="text-xl font-semibold text-gray-800 mb-2 flex items-center gap-2">
            <div className="w-1 h-6 rounded-full" style={{ backgroundColor: colors.bleu }}></div>
            Mot de passe oublié
          </h2>
          
          <p className="text-sm text-gray-500 mb-6">{getStepTitle()}</p>

          {/* Indicateur d'étapes */}
          <div className="flex items-center justify-between mb-8">
            {[1, 2, 3].map((s) => (
              <React.Fragment key={s}>
                <div className="flex items-center">
                  <div className={`
                    w-8 h-8 rounded-full flex items-center justify-center text-sm font-medium transition-all
                    ${step > s ? 'bg-green-500 text-white' : ''}
                    ${step === s ? 'text-white' : ''}
                    ${step < s ? 'bg-gray-200 text-gray-500' : ''}
                  `}
                  style={step === s ? { backgroundColor: colors.bleu } : {}}
                  >
                    {step > s ? <CheckCircle size={16} /> : s}
                  </div>
                </div>
                {s < 3 && (
                  <div className={`
                    flex-1 h-1 mx-2 rounded transition-all
                    ${step > s ? 'bg-green-500' : 'bg-gray-200'}
                  `} />
                )}
              </React.Fragment>
            ))}
          </div>

          {/* Messages */}
          {error && (
            <div className="mb-6 p-4 bg-red-50 border border-red-200 rounded-xl flex items-start gap-3">
              <AlertCircle className="text-red-500 flex-shrink-0 mt-0.5" size={18} />
              <p className="text-red-600 text-sm">{error}</p>
            </div>
          )}
          
          {message && (
            <div className="mb-6 p-4 bg-green-50 border border-green-200 rounded-xl flex items-start gap-3">
              <CheckCircle className="text-green-500 flex-shrink-0" size={18} />
              <p className="text-green-600 text-sm">{message}</p>
            </div>
          )}

          {/* Étape 1: Email */}
          {step === 1 && (
            <form onSubmit={handleSendCode} className="space-y-5">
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
                    className="pl-10 w-full p-3 border border-gray-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-400 focus:border-transparent transition-all"
                    placeholder="admin@allergocare.com"
                    required
                    disabled={loading}
                  />
                </div>
              </div>
              
              <button
                type="submit"
                disabled={loading}
                className="w-full py-3 rounded-xl text-white font-semibold flex items-center justify-center gap-2 shadow-lg hover:shadow-xl transition-all disabled:opacity-70 disabled:cursor-not-allowed"
                style={{ background: `linear-gradient(135deg, ${colors.vert} 0%, ${colors.bleu} 100%)` }}
              >
                {loading ? (
                  <>
                    <div className="animate-spin rounded-full h-5 w-5 border-2 border-white border-t-transparent"></div>
                    <span>Envoi en cours...</span>
                  </>
                ) : (
                  <>
                    <Send size={18} />
                    <span>Envoyer le code</span>
                  </>
                )}
              </button>
            </form>
          )}

          {/* Étape 2: Code OTP - CORRIGÉ */}
          {step === 2 && (
            <form onSubmit={handleVerifyCode} className="space-y-5">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Code de vérification
                </label>
                <input
                  type="text"
                  value={code}
                  onChange={(e) => setCode(e.target.value.replace(/[^0-9]/g, '').slice(0, 6))}
                  className="w-full p-3 border border-gray-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-400 focus:border-transparent transition-all text-center text-2xl tracking-widest font-mono"
                  placeholder="••••••"
                  maxLength="6"
                  required
                  disabled={loading}
                  autoFocus
                />
                <p className="text-xs text-gray-400 mt-2 text-center">
                  Code envoyé à {email}
                </p>
              </div>
              
              <button
                type="submit"
                disabled={loading || code.length !== 6}
                className="w-full py-3 rounded-xl text-white font-semibold flex items-center justify-center gap-2 shadow-lg hover:shadow-xl transition-all disabled:opacity-70 disabled:cursor-not-allowed"
                style={{ background: `linear-gradient(135deg, ${colors.vert} 0%, ${colors.bleu} 100%)` }}
              >
                {loading ? (
                  <>
                    <div className="animate-spin rounded-full h-5 w-5 border-2 border-white border-t-transparent"></div>
                    <span>Vérification...</span>
                  </>
                ) : (
                  <>
                    <CheckCircle size={18} />
                    <span>Vérifier</span>
                  </>
                )}
              </button>

              <button
                type="button"
                onClick={handleResendCode}
                disabled={loading}
                className="w-full text-sm text-blue-600 hover:text-blue-800 transition-colors disabled:opacity-50"
              >
                Renvoyer le code
              </button>
            </form>
          )}

          {/* Étape 3: Nouveau mot de passe */}
          {step === 3 && (
            <form onSubmit={handleResetPassword} className="space-y-5">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Nouveau mot de passe
                </label>
                <div className="relative group">
                  <div className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 group-focus-within:text-[#50A5D5] transition-colors">
                    <Lock size={18} />
                  </div>
                  <input
                    type={showPassword ? "text" : "password"}
                    value={newPassword}
                    onChange={(e) => setNewPassword(e.target.value)}
                    className="pl-10 pr-12 w-full p-3 border border-gray-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-400 focus:border-transparent transition-all"
                    placeholder="••••••••"
                    required
                    disabled={loading}
                    minLength={6}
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
              
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Confirmer le mot de passe
                </label>
                <div className="relative group">
                  <div className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 group-focus-within:text-[#50A5D5] transition-colors">
                    <Lock size={18} />
                  </div>
                  <input
                    type={showConfirmPassword ? "text" : "password"}
                    value={confirmPassword}
                    onChange={(e) => setConfirmPassword(e.target.value)}
                    className="pl-10 pr-12 w-full p-3 border border-gray-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-400 focus:border-transparent transition-all"
                    placeholder="••••••••"
                    required
                    disabled={loading}
                    minLength={6}
                  />
                  <button 
                    type="button" 
                    onClick={() => setShowConfirmPassword(!showConfirmPassword)}
                    className="absolute right-3 top-1/2 transform -translate-y-1/2 text-gray-400 hover:text-gray-600 transition-colors"
                  >
                    {showConfirmPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                  </button>
                </div>
              </div>

              <div className="p-3 bg-blue-50 rounded-lg border border-blue-200">
                <p className="text-xs text-blue-600 flex items-center gap-1">
                  <KeyRound size={14} />
                  <span>Minimum 6 caractères</span>
                </p>
              </div>
              
              <button
                type="submit"
                disabled={loading}
                className="w-full py-3 rounded-xl text-white font-semibold flex items-center justify-center gap-2 shadow-lg hover:shadow-xl transition-all disabled:opacity-70 disabled:cursor-not-allowed"
                style={{ background: `linear-gradient(135deg, ${colors.vert} 0%, ${colors.bleu} 100%)` }}
              >
                {loading ? (
                  <>
                    <div className="animate-spin rounded-full h-5 w-5 border-2 border-white border-t-transparent"></div>
                    <span>Réinitialisation...</span>
                  </>
                ) : (
                  <>
                    <KeyRound size={18} />
                    <span>Réinitialiser</span>
                  </>
                )}
              </button>
            </form>
          )}
        </div>

        <div className="text-center mt-4">
          <span className="text-xs text-gray-400 hover:text-gray-600 transition-colors">
            Espace Administration AllergoCare
          </span>
        </div>
      </div>
    </div>
  );
};

export default ForgotPasswordAdmin;