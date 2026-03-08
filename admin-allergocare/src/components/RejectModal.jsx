import React, { useState } from 'react';
import { X, AlertCircle } from 'lucide-react';

const RejectModal = ({ show, onClose, user, onConfirm }) => {
  const [message, setMessage] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);

  if (!show || !user) return null;

  const handleSubmit = async (e) => {
    e.preventDefault();
    setIsSubmitting(true);
    
    const messageRejet = message.trim() || 
      "Les informations fournies n'ont pas pu être vérifiées. Veuillez contacter notre support pour plus de détails.";
    
    await onConfirm(user._id, user.type, messageRejet);
    setIsSubmitting(false);
  };

  const userType = user.type === 'medecin' ? 'médecin' : 'magasin';

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-3 sm:p-4 z-50">
      <div className="bg-white rounded-xl w-full max-w-md shadow-2xl">
        <div className="bg-gradient-to-r from-red-600 to-orange-600 p-4 rounded-t-xl">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-bold text-white flex items-center gap-2">
              <AlertCircle size={20} />
              Rejeter le compte
            </h2>
            <button onClick={onClose} className="text-white hover:text-gray-200 p-1 rounded-full hover:bg-white/20">
              <X size={20} />
            </button>
          </div>
          <p className="text-red-100 text-sm mt-1">
            {userType} - {user.email}
          </p>
        </div>

        <form onSubmit={handleSubmit} className="p-5">
          <div className="mb-4">
            <p className="text-sm text-gray-600 mb-3">
              Vous êtes sur le point de rejeter la demande d'inscription de ce {userType}. 
              Un email sera envoyé à l'utilisateur avec le message ci-dessous.
            </p>

            <label className="block text-sm font-medium text-gray-700 mb-2">
              Message de rejet (optionnel)
            </label>
            <textarea
              value={message}
              onChange={(e) => setMessage(e.target.value)}
              className="w-full p-3 border border-gray-300 rounded-lg focus:border-red-500 focus:ring-1 focus:ring-red-500 outline-none text-sm"
              rows="4"
              placeholder="Expliquez la raison du rejet..."
            />
            <p className="text-xs text-gray-400 mt-1">
              Si vous laissez ce champ vide, un message par défaut sera envoyé.
            </p>
          </div>

          <div className="flex gap-2 pt-3 border-t border-gray-200">
            <button
              type="submit"
              disabled={isSubmitting}
              className="flex-1 py-2.5 bg-gradient-to-r from-red-600 to-orange-600 text-white font-medium rounded-lg hover:opacity-90 transition-opacity disabled:opacity-50 text-sm"
            >
              {isSubmitting ? 'Traitement...' : 'Confirmer le rejet'}
            </button>
            <button
              type="button"
              onClick={onClose}
              className="px-4 py-2.5 border border-gray-300 rounded-lg text-gray-600 hover:bg-gray-50 transition-colors text-sm font-medium"
            >
              Annuler
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default RejectModal;