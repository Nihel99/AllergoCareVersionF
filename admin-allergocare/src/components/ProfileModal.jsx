import React from 'react';
import { X, Save, Lock, Edit, AlertCircle } from 'lucide-react';

const ProfileModal = ({ show, onClose, adminProfile, profileForm, setProfileForm, handleUpdateProfile, updating }) => {
  if (!show) return null;

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-3 sm:p-4 z-50">
      <div className="bg-white rounded-xl w-full max-w-md max-h-[90vh] overflow-y-auto shadow-2xl">
        <div className="bg-gradient-to-r from-blue-600 to-green-600 p-4 sticky top-0">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-bold text-white">Mon Profil</h2>
            <button onClick={onClose} className="text-white hover:text-gray-200 p-1 rounded-full hover:bg-white/20 transition-colors">
              <X size={20} />
            </button>
          </div>
          <p className="text-blue-100 text-sm mt-1">Gérez vos informations personnelles</p>
        </div>

        <div className="p-4 sm:p-5">
          <div className="bg-blue-50 p-3 sm:p-4 rounded-lg mb-4 border border-blue-200">
            <p className="text-xs font-semibold text-blue-800 mb-2 flex items-center gap-1">
              <span className="w-1 h-3 bg-blue-600 rounded-full"></span>
              VOS INFORMATIONS ACTUELLES
            </p>
            <div className="space-y-2">
              <div className="flex flex-col sm:flex-row sm:items-center bg-white p-2 rounded border border-blue-100">
                <span className="text-xs sm:text-sm font-medium text-gray-600 sm:w-20">Nom :</span>
                <span className="text-sm sm:text-base font-semibold text-gray-800 break-all">{adminProfile?.nom || 'Admin'}</span>
              </div>
              <div className="flex flex-col sm:flex-row sm:items-center bg-white p-2 rounded border border-blue-100">
                <span className="text-xs sm:text-sm font-medium text-gray-600 sm:w-20">Email :</span>
                <span className="text-sm sm:text-base font-semibold text-gray-800 break-all">{adminProfile?.email || 'admin@test.com'}</span>
              </div>
            </div>
          </div>

          <form onSubmit={handleUpdateProfile}>
            <div className="mb-4">
              <p className="text-sm font-semibold text-gray-700 mb-3 flex items-center gap-2">
                <Edit size={16} className="text-blue-600" />
                MODIFIER MES INFORMATIONS
              </p>
              <div className="space-y-3">
                <div>
                  <label className="block text-xs font-medium text-gray-600 mb-1">
                    Nouveau nom
                  </label>
                  <input 
                    type="text" 
                    value={profileForm.nom}
                    onChange={(e) => setProfileForm({...profileForm, nom: e.target.value})}
                    className="w-full p-2 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-1 focus:ring-blue-500 outline-none text-sm"
                    placeholder={adminProfile?.nom || "Entrez votre nouveau nom"}
                  />
                  <p className="text-xs text-gray-400 mt-1">
                    Laissez vide pour conserver le nom actuel
                  </p>
                </div>
                <div>
                  <label className="block text-xs font-medium text-gray-600 mb-1">
                    Nouvel email
                  </label>
                  <input 
                    type="email" 
                    value={profileForm.email}
                    onChange={(e) => setProfileForm({...profileForm, email: e.target.value})}
                    className="w-full p-2 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-1 focus:ring-blue-500 outline-none text-sm"
                    placeholder={adminProfile?.email || "Entrez votre nouvel email"}
                  />
                  <p className="text-xs text-gray-400 mt-1">
                    Laissez vide pour conserver l'email actuel
                  </p>
                </div>
              </div>
            </div>

            <div className="mb-4 pt-3 border-t border-gray-200">
              <p className="text-sm font-semibold text-gray-700 mb-3 flex items-center gap-2">
                <Lock size={16} className="text-yellow-600" />
                CHANGER LE MOT DE PASSE
              </p>
              <div className="space-y-3">
                <div>
                  <label className="block text-xs font-medium text-gray-600 mb-1">
                    Mot de passe actuel <span className="text-red-500">*</span>
                  </label>
                  <input 
                    type="password" 
                    value={profileForm.motDePasseActuel}
                    onChange={(e) => setProfileForm({...profileForm, motDePasseActuel: e.target.value})}
                    className="w-full p-2 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-1 focus:ring-blue-500 outline-none text-sm"
                    placeholder="••••••••"
                  />
                </div>
                <div>
                  <label className="block text-xs font-medium text-gray-600 mb-1">
                    Nouveau mot de passe
                  </label>
                  <input 
                    type="password" 
                    value={profileForm.nouveauMotDePasse}
                    onChange={(e) => setProfileForm({...profileForm, nouveauMotDePasse: e.target.value})}
                    className="w-full p-2 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-1 focus:ring-blue-500 outline-none text-sm"
                    placeholder="••••••••"
                  />
                </div>
                <div>
                  <label className="block text-xs font-medium text-gray-600 mb-1">
                    Confirmer le mot de passe
                  </label>
                  <input 
                    type="password" 
                    value={profileForm.confirmerMotDePasse}
                    onChange={(e) => setProfileForm({...profileForm, confirmerMotDePasse: e.target.value})}
                    className="w-full p-2 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-1 focus:ring-blue-500 outline-none text-sm"
                    placeholder="••••••••"
                  />
                </div>
              </div>
              
              <div className="flex items-start gap-2 mt-3 p-2 bg-yellow-50 rounded-lg border border-yellow-100">
                <AlertCircle size={14} className="text-yellow-600 flex-shrink-0 mt-0.5" />
                <p className="text-xs text-yellow-700">
                  <span className="font-medium">Important :</span> Remplissez ces champs uniquement si vous voulez changer votre mot de passe. 
                  Sinon, laissez-les vides.
                </p>
              </div>
            </div>

            <div className="flex flex-col sm:flex-row gap-2 pt-3 border-t border-gray-200">
              <button 
                type="submit" 
                disabled={updating}
                className="w-full sm:flex-1 py-2.5 bg-gradient-to-r from-blue-600 to-green-600 text-white font-medium rounded-lg hover:opacity-90 transition-opacity disabled:opacity-50 text-sm flex items-center justify-center gap-2 shadow-md"
              >
                {updating ? (
                  <>
                    <div className="animate-spin rounded-full h-4 w-4 border-2 border-white border-t-transparent"></div>
                    <span>Mise à jour...</span>
                  </>
                ) : (
                  <>
                    <Save size={16} />
                    <span>Sauvegarder</span>
                  </>
                )}
              </button>
              <button 
                type="button" 
                onClick={onClose}
                className="w-full sm:w-auto px-4 py-2.5 border border-gray-300 rounded-lg text-gray-600 hover:bg-gray-50 transition-colors text-sm font-medium"
              >
                Annuler
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
  );
};

export default ProfileModal;