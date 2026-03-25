import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { useNavigate } from 'react-router-dom';
import { 
  LayoutDashboard, Users, Stethoscope, Store, 
  LogOut, XCircle, CheckCircle, Eye, Settings,
  RefreshCw, ChevronRight, User, AlertCircle,
  Save, X, Edit, Lock, Menu, FileText,
  Download, ExternalLink, Image as ImageIcon,
  Calendar, Mail, Phone, MapPin, Briefcase,
  Tag, Clock, CheckSquare, XSquare, Bell,
  UserCheck, UserX, Clock as ClockIcon
} from 'lucide-react';
import toast from 'react-hot-toast';
import ProfileModal from './ProfileModal';

const AdminDashboard = () => {
  const [users, setUsers] = useState({ magasins: [], medecins: [], personnes: [], total: 0 });
  const [selectedUser, setSelectedUser] = useState(null);
  const [showDetails, setShowDetails] = useState(false);
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [mobileSidebarOpen, setMobileSidebarOpen] = useState(false);
  const [activeTab, setActiveTab] = useState('tous');
  const [refreshing, setRefreshing] = useState(false);
  const [showProfile, setShowProfile] = useState(false);
  const [adminProfile, setAdminProfile] = useState(null);
  const [showNotifications, setShowNotifications] = useState(false);
  const [profileForm, setProfileForm] = useState({
    nom: '',
    email: '',
    motDePasseActuel: '',
    nouveauMotDePasse: '',
    confirmerMotDePasse: ''
  });
  const [updating, setUpdating] = useState(false);
  const navigate = useNavigate();

  const colors = {
    vert: '#4CAF86',
    bleu: '#50A5D5',
    jaune: '#FBD85C'
  };

  useEffect(() => {
    fetchUsers();
    fetchAdminProfile();
    
    const handleResize = () => {
      if (window.innerWidth < 768) {
        setSidebarOpen(false);
      } else {
        setSidebarOpen(true);
      }
    };
    
    window.addEventListener('resize', handleResize);
    handleResize();
    
    return () => window.removeEventListener('resize', handleResize);
  }, []);

  const fetchUsers = async () => {
    try {
      const token = localStorage.getItem('token');
      const response = await axios.get('http://localhost:8000/api/admin/utilisateurs', {
        headers: { Authorization: `Bearer ${token}` }
      });
      setUsers(response.data);
    } catch (error) {
      if (error.response?.status === 401) {
        localStorage.removeItem('token');
        navigate('/');
      }
    }
  };

  const fetchAdminProfile = async () => {
    try {
      const token = localStorage.getItem('token');
      const response = await axios.get('http://localhost:8000/api/admin/profil', {
        headers: { Authorization: `Bearer ${token}` }
      });
      if (response.data.succes) {
        setAdminProfile(response.data.admin);
        setProfileForm(prev => ({
          ...prev,
          nom: response.data.admin.nom || '',
          email: response.data.admin.email || ''
        }));
      }
    } catch (error) {
      console.error("Erreur chargement profil:", error);
    }
  };

  // COMPTAGE DES DEMANDES EN ATTENTE
  const getPendingRequests = () => {
    const pendingMedecins = users.medecins?.filter(m => m.estVerifie && !m.estAccepte && m.statut !== 'refuse') || [];
    const pendingMagasins = users.magasins?.filter(m => m.estVerifie && !m.estAccepte && m.statut !== 'refuse') || [];
    return {
      total: pendingMedecins.length + pendingMagasins.length,
      medecins: pendingMedecins.length,
      magasins: pendingMagasins.length,
      medecinsList: pendingMedecins,
      magasinsList: pendingMagasins
    };
  };

  const pendingRequests = getPendingRequests();

  // ✅ NOUVELLE FONCTION : Badge de vérification annuaire
  const getAnnuaireVerificationBadge = (medecin) => {
    if (!medecin || medecin.type !== 'medecin') return null;
    
    const verification = medecin.verificationAnnuaire;
    
    if (!verification) {
      return (
        <span className="inline-flex items-center gap-1 px-2 py-1 bg-gray-100 text-gray-600 text-xs rounded-full">
          <AlertCircle size={12} />
          Non vérifié
        </span>
      );
    }
    
    if (verification.existeDansAnnuaire && verification.emailCorrespond) {
      return (
        <span className="inline-flex items-center gap-1 px-2 py-1 bg-green-100 text-green-700 text-xs rounded-full">
          <CheckCircle size={12} />
          ✅ Existe dans l'annuaire
        </span>
      );
    } else if (verification.niveau === 'partiel') {
      return (
        <span className="inline-flex items-center gap-1 px-2 py-1 bg-orange-100 text-orange-700 text-xs rounded-full cursor-pointer group relative">
          <AlertCircle size={12} />
          ⚠️ Email non correspondant
          <div className="absolute bottom-full left-0 mb-1 hidden group-hover:block bg-gray-800 text-white text-xs rounded p-2 w-48 z-10">
            Email attendu: {verification.detailsAnnuaire?.email || 'Non disponible'}
          </div>
        </span>
      );
    } else if (verification.niveau === 'email_seul') {
      return (
        <span className="inline-flex items-center gap-1 px-2 py-1 bg-red-100 text-red-700 text-xs rounded-full cursor-pointer group relative">
          <XCircle size={12} />
          ❌ Email associé à un autre médecin
          <div className="absolute bottom-full left-0 mb-1 hidden group-hover:block bg-gray-800 text-white text-xs rounded p-2 w-56 z-10">
            {verification.detailsAnnuaire?.nom} {verification.detailsAnnuaire?.prenom} - {verification.detailsAnnuaire?.lib_spec}
          </div>
        </span>
      );
    } else {
      return (
        <span className="inline-flex items-center gap-1 px-2 py-1 bg-red-100 text-red-700 text-xs rounded-full">
          <XCircle size={12} />
          ❌ N'existe pas dans l'annuaire
        </span>
      );
    }
  };

  // ✅ NOUVELLE FONCTION : Message détaillé pour le modal
  const getAnnuaireMessage = (medecin) => {
    if (!medecin || medecin.type !== 'medecin') return null;
    
    const verification = medecin.verificationAnnuaire;
    
    if (!verification) {
      return (
        <div className="bg-gray-50 p-3 rounded-lg">
          <p className="text-sm text-gray-600">Aucune vérification effectuée</p>
        </div>
      );
    }
    
    if (verification.existeDansAnnuaire && verification.emailCorrespond) {
      return (
        <div className="bg-green-50 border border-green-200 rounded-lg p-4">
          <div className="flex items-start gap-3">
            <CheckCircle size={20} className="text-green-600 mt-0.5" />
            <div>
              <h4 className="font-semibold text-green-800">✅ Médecin trouvé dans l'annuaire officiel</h4>
              <p className="text-sm text-green-700 mt-1">
                Toutes les informations correspondent à l'annuaire des médecins spécialistes en Tunisie.
              </p>
              {verification.detailsAnnuaire && (
                <div className="mt-2 text-xs text-green-600">
                  <p>📋 Détails annuaire:</p>
                  <p>• Spécialité: {verification.detailsAnnuaire.lib_spec}</p>
                  <p>• Adresse: {verification.detailsAnnuaire.adr1}</p>
                  <p>• Gouvernorat: {verification.detailsAnnuaire.lib_gouv}</p>
                  <p>• Téléphone: {verification.detailsAnnuaire.tel || 'Non renseigné'}</p>
                </div>
              )}
            </div>
          </div>
        </div>
      );
    } else if (verification.niveau === 'partiel') {
      return (
        <div className="bg-orange-50 border border-orange-200 rounded-lg p-4">
          <div className="flex items-start gap-3">
            <AlertCircle size={20} className="text-orange-600 mt-0.5" />
            <div>
              <h4 className="font-semibold text-orange-800">⚠️ Information partielle</h4>
              <p className="text-sm text-orange-700 mt-1">
                Le médecin existe dans l'annuaire mais avec un email différent.
              </p>
              {verification.detailsAnnuaire && (
                <div className="mt-2 text-xs text-orange-600">
                  <p>📧 Email attendu: <strong>{verification.detailsAnnuaire.email || 'Non renseigné'}</strong></p>
                  <p className="mt-1">📋 Autres informations:</p>
                  <p>• Spécialité: {verification.detailsAnnuaire.lib_spec}</p>
                  <p>• Adresse: {verification.detailsAnnuaire.adr1}</p>
                  <p>• Gouvernorat: {verification.detailsAnnuaire.lib_gouv}</p>
                </div>
              )}
              <p className="text-xs text-orange-600 mt-2">
                {verification.suggestion || "Veuillez contacter le médecin pour utiliser l'email officiel."}
              </p>
            </div>
          </div>
        </div>
      );
    } else if (verification.niveau === 'email_seul') {
      return (
        <div className="bg-red-50 border border-red-200 rounded-lg p-4">
          <div className="flex items-start gap-3">
            <XCircle size={20} className="text-red-600 mt-0.5" />
            <div>
              <h4 className="font-semibold text-red-800">❌ Conflit d'email</h4>
              <p className="text-sm text-red-700 mt-1">
                Cet email est associé à un autre médecin dans l'annuaire.
              </p>
              {verification.detailsAnnuaire && (
                <div className="mt-2 text-xs text-red-600">
                  <p>👨‍⚕️ Médecin associé: <strong>{verification.detailsAnnuaire.nom} {verification.detailsAnnuaire.prenom}</strong></p>
                  <p>• Spécialité: {verification.detailsAnnuaire.lib_spec}</p>
                  <p>• Gouvernorat: {verification.detailsAnnuaire.lib_gouv}</p>
                </div>
              )}
              <p className="text-xs text-red-600 mt-2">
                {verification.suggestion || "Veuillez demander au médecin d'utiliser son email professionnel."}
              </p>
            </div>
          </div>
        </div>
      );
    } else {
      return (
        <div className="bg-red-50 border border-red-200 rounded-lg p-4">
          <div className="flex items-start gap-3">
            <XCircle size={20} className="text-red-600 mt-0.5" />
            <div>
              <h4 className="font-semibold text-red-800">❌ Médecin non trouvé dans l'annuaire</h4>
              <p className="text-sm text-red-700 mt-1">
                Aucune correspondance trouvée dans l'annuaire officiel des médecins spécialistes en Tunisie.
              </p>
              <div className="mt-2 text-xs text-red-600">
                <p>🔍 Informations vérifiées:</p>
                <p>• Nom: {medecin.nom}</p>
                <p>• Prénom: {medecin.prenom}</p>
                <p>• Spécialité: {medecin.specialite}</p>
                <p>• Email: {medecin.email}</p>
              </div>
              <p className="text-xs text-red-600 mt-2">
                {verification.suggestion || "Veuillez vérifier manuellement les informations du médecin avant de valider son compte."}
              </p>
            </div>
          </div>
        </div>
      );
    }
  };

  const handleUpdateProfile = async (e) => {
    e.preventDefault();
    
    if (profileForm.nouveauMotDePasse && profileForm.nouveauMotDePasse !== profileForm.confirmerMotDePasse) {
      toast.error('Les mots de passe ne correspondent pas');
      return;
    }
    
    setUpdating(true);
    const toastId = toast.loading('Mise à jour du profil...');
    
    try {
      const token = localStorage.getItem('token');
      
      const dataToSend = {};
      
      if (profileForm.nom && profileForm.nom !== adminProfile?.nom) {
        dataToSend.nom = profileForm.nom;
      }
      
      if (profileForm.email && profileForm.email !== adminProfile?.email) {
        dataToSend.email = profileForm.email;
      }
      
      if (profileForm.motDePasseActuel && profileForm.nouveauMotDePasse) {
        dataToSend.motDePasseActuel = profileForm.motDePasseActuel;
        dataToSend.nouveauMotDePasse = profileForm.nouveauMotDePasse;
      }
      
      if (Object.keys(dataToSend).length === 0) {
        toast.success('Aucune modification détectée', { id: toastId });
        setUpdating(false);
        return;
      }
      
      const response = await axios.put(
        'http://localhost:8000/api/admin/profil',
        dataToSend,
        { headers: { Authorization: `Bearer ${token}` } }
      );
      
      if (response.data.succes) {
        toast.success('✅ Profil mis à jour avec succès !', { id: toastId });
        
        setAdminProfile(response.data.admin);
        setProfileForm(prev => ({
          ...prev,
          nom: response.data.admin.nom,
          email: response.data.admin.email,
          motDePasseActuel: '',
          nouveauMotDePasse: '',
          confirmerMotDePasse: ''
        }));
        
        if (response.data.token) {
          localStorage.setItem('token', response.data.token);
          toast.success('Email modifié, reconnexion nécessaire au prochain chargement');
        }
        
        setTimeout(() => setShowProfile(false), 1500);
      }
    } catch (error) {
      console.error("Erreur complète:", error);
      const errorMessage = error.response?.data?.message || '❌ Erreur lors de la mise à jour';
      toast.error(errorMessage, { id: toastId });
    } finally {
      setUpdating(false);
    }
  };

  const handleActiver = async (id, type) => {
    if (!window.confirm(`✅ Voulez-vous activer cet utilisateur ?`)) return;
    
    const toastId = toast.loading('Activation en cours...');
    
    try {
      const token = localStorage.getItem('token');
      await axios.put('http://localhost:8000/api/admin/accepter-utilisateur', { id, type }, {
        headers: { Authorization: `Bearer ${token}` }
      });
      toast.success('✅ Utilisateur activé avec succès !', { id: toastId });
      fetchUsers();
    } catch (error) {
      toast.error('❌ Erreur lors de l\'activation', { id: toastId });
    }
  };

  const handleRejeter = async (id, type) => {
    if (!window.confirm(`❌ Voulez-vous rejeter cet utilisateur ?`)) return;
    
    const toastId = toast.loading('Rejet en cours...');
    
    try {
      const token = localStorage.getItem('token');
      await axios.put('http://localhost:8000/api/admin/rejeter-utilisateur', { id, type }, {
        headers: { Authorization: `Bearer ${token}` }
      });
      toast.success('✅ Utilisateur rejeté', { id: toastId });
      fetchUsers();
    } catch (error) {
      toast.error('❌ Erreur lors du rejet', { id: toastId });
    }
  };

  const rafraichir = async () => {
    setRefreshing(true);
    await fetchUsers();
    setRefreshing(false);
  };

  const safeUsers = {
    magasins: users?.magasins || [],
    medecins: users?.medecins || [],
    personnes: users?.personnes || [],
    total: users?.total || 0
  };

  const allUsers = [
    ...safeUsers.magasins.map(u => ({...u, type: 'magasin'})),
    ...safeUsers.medecins.map(u => ({...u, type: 'medecin'})),
    ...safeUsers.personnes.map(u => ({...u, type: 'personne'}))
  ];

  const getFilteredUsers = () => {
    switch(activeTab) {
      case 'medecins': return allUsers.filter(u => u.type === 'medecin');
      case 'magasins': return allUsers.filter(u => u.type === 'magasin');
      case 'personnes': return allUsers.filter(u => u.type === 'personne');
      default: return allUsers;
    }
  };

  const filteredUsers = getFilteredUsers();

  const stats = [
    { label: 'Total', value: safeUsers.total, icon: Users, color: 'from-gray-700 to-gray-800' },
    { label: 'Médecins', value: safeUsers.medecins.length, icon: Stethoscope, color: 'from-blue-500 to-blue-600' },
    { label: 'Magasins', value: safeUsers.magasins.length, icon: Store, color: 'from-blue-600 to-blue-700' },
    { label: 'Personnes', value: safeUsers.personnes.length, icon: User, color: 'from-green-500 to-green-600' }
  ];

  // COMPOSANT DE NOTIFICATION
  const NotificationBell = () => (
    <div className="relative">
      <button
        onClick={() => setShowNotifications(!showNotifications)}
        className="p-2 hover:bg-gray-100 rounded-lg relative"
      >
        <Bell size={20} className="text-gray-600" />
        {pendingRequests.total > 0 && (
          <span className="absolute -top-1 -right-1 bg-red-500 text-white text-xs rounded-full w-5 h-5 flex items-center justify-center animate-pulse">
            {pendingRequests.total}
          </span>
        )}
      </button>

      {showNotifications && (
        <div className="absolute right-0 mt-2 w-80 bg-white rounded-lg shadow-xl border z-50">
          <div className="p-3 border-b bg-gray-50 rounded-t-lg">
            <h3 className="font-semibold text-gray-800 flex items-center gap-2">
              <Bell size={16} className="text-blue-600" />
              Demandes en attente
            </h3>
          </div>
          
          <div className="max-h-96 overflow-y-auto">
            {pendingRequests.total === 0 ? (
              <div className="p-4 text-center text-gray-500">
                <CheckCircle size={32} className="mx-auto mb-2 text-green-500" />
                <p className="text-sm">Aucune demande en attente</p>
              </div>
            ) : (
              <>
                {/* Médecins en attente */}
                {pendingRequests.medecinsList.length > 0 && (
                  <div className="p-3">
                    <div className="flex items-center gap-2 mb-2">
                      <Stethoscope size={14} className="text-blue-600" />
                      <span className="text-xs font-medium text-gray-600">
                        Médecins ({pendingRequests.medecinsList.length})
                      </span>
                    </div>
                    {pendingRequests.medecinsList.map(medecin => (
                      <div 
                        key={medecin._id}
                        className="p-2 hover:bg-blue-50 rounded-lg cursor-pointer mb-1 border-l-3 border-blue-500 pl-3"
                        onClick={() => {
                          setSelectedUser({...medecin, type: 'medecin'});
                          setShowDetails(true);
                          setShowNotifications(false);
                        }}
                      >
                        <div className="flex justify-between items-center">
                          <div>
                            <p className="font-medium text-sm">{medecin.nom} {medecin.prenom}</p>
                            <p className="text-xs text-gray-500">{medecin.email}</p>
                          </div>
                          <div className="flex gap-1">
                            <span className="px-1.5 py-0.5 bg-yellow-100 text-yellow-700 rounded text-xs">
                              En attente
                            </span>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                )}

                {/* Magasins en attente */}
                {pendingRequests.magasinsList.length > 0 && (
                  <div className="p-3 border-t">
                    <div className="flex items-center gap-2 mb-2">
                      <Store size={14} className="text-green-600" />
                      <span className="text-xs font-medium text-gray-600">
                        Magasins ({pendingRequests.magasinsList.length})
                      </span>
                    </div>
                    {pendingRequests.magasinsList.map(magasin => (
                      <div 
                        key={magasin._id}
                        className="p-2 hover:bg-green-50 rounded-lg cursor-pointer mb-1 border-l-3 border-green-500 pl-3"
                        onClick={() => {
                          setSelectedUser({...magasin, type: 'magasin'});
                          setShowDetails(true);
                          setShowNotifications(false);
                        }}
                      >
                        <div className="flex justify-between items-center">
                          <div>
                            <p className="font-medium text-sm">{magasin.nomMagasin}</p>
                            <p className="text-xs text-gray-500">{magasin.email}</p>
                          </div>
                          <div className="flex gap-1">
                            <span className="px-1.5 py-0.5 bg-yellow-100 text-yellow-700 rounded text-xs">
                              En attente
                            </span>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </>
            )}
          </div>

          {pendingRequests.total > 0 && (
            <div className="p-3 border-t bg-gray-50 rounded-b-lg">
              <button
                onClick={() => setActiveTab('tous')}
                className="w-full text-xs text-blue-600 hover:text-blue-800 font-medium"
              >
                Voir toutes les demandes
              </button>
            </div>
          )}
        </div>
      )}
    </div>
  );

  const StatCard = ({ stat }) => (
    <div className="bg-white rounded-xl shadow-lg p-6 hover:shadow-xl transition-all duration-300 border border-gray-100">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm text-gray-500 font-medium mb-1">{stat.label}</p>
          <p className="text-3xl font-bold text-gray-800">{stat.value}</p>
        </div>
        <div className={`bg-gradient-to-r ${stat.color} p-4 rounded-xl text-white shadow-md`}>
          <stat.icon size={24} />
        </div>
      </div>
    </div>
  );

  const UserRow = ({ user }) => {
    const getStatusBadge = () => {
      if (user.estAccepte) {
        return <span className="px-2 py-1 bg-green-100 text-green-700 text-xs font-medium rounded-full">Activé</span>;
      } else if (user.estVerifie) {
        return <span className="px-2 py-1 bg-yellow-100 text-yellow-700 text-xs font-medium rounded-full">En attente</span>;
      } else if (user.statut === 'refuse') {
        return <span className="px-2 py-1 bg-red-100 text-red-700 text-xs font-medium rounded-full">Rejeté</span>;
      } else {
        return <span className="px-2 py-1 bg-gray-100 text-gray-700 text-xs font-medium rounded-full">Non vérifié</span>;
      }
    };

    return (
      <tr className="hover:bg-gray-50 border-b border-gray-200">
        <td className="px-2 sm:px-4 py-2 sm:py-3">
          <div className="flex items-center gap-2 sm:gap-3">
            <div className="w-6 h-6 sm:w-8 sm:h-8 rounded-full flex items-center justify-center text-white font-bold text-xs"
              style={{ backgroundColor: user.type === 'personne' ? '#4CAF86' : '#50A5D5' }}>
              {user.type === 'medecin' ? 'M' : user.type === 'magasin' ? 'S' : 'P'}
            </div>
            <div className="min-w-0">
              <p className="font-medium text-xs sm:text-sm text-gray-800 truncate max-w-[120px] sm:max-w-none">
                {user.type === 'magasin' 
                  ? `${user.nomresponsable || ''} ${user.prenomresponsable || ''}`
                  : `${user.nom || ''} ${user.prenom || ''}`}
              </p>
              <p className="text-xs text-gray-500 truncate max-w-[120px] sm:max-w-none">{user.email}</p>
            </div>
          </div>
        </td>
        <td className="px-2 sm:px-4 py-2 sm:py-3">
          <div className="flex flex-col gap-1">
            <span className="inline-block px-1.5 sm:px-2 py-0.5 text-xs font-medium rounded-full w-fit whitespace-nowrap"
              style={{
                backgroundColor: user.type === 'personne' ? '#4CAF8615' : '#50A5D515',
                color: user.type === 'personne' ? '#4CAF86' : '#50A5D5'
              }}>
              {user.type === 'medecin' ? 'Médecin' : user.type === 'magasin' ? 'Magasin' : 'Personne'}
            </span>
            {getStatusBadge()}
            {/* ✅ AJOUT : Badge de vérification annuaire pour les médecins */}
            {user.type === 'medecin' && getAnnuaireVerificationBadge(user)}
          </div>
        </td>
        <td className="px-2 sm:px-4 py-2 sm:py-3">
          <div className="flex items-center gap-1 sm:gap-2">
            <button
              onClick={() => { setSelectedUser(user); setShowDetails(true); }}
              className="flex items-center gap-1 px-2 sm:px-3 py-1 bg-blue-600 text-white rounded text-xs hover:bg-blue-700 transition-colors"
              title="Voir détails complets"
            >
              <FileText size={14} className="sm:w-4 sm:h-4" />
              <span className="hidden sm:inline">Détails</span>
            </button>
            
            {user.estVerifie && !user.estAccepte && user.statut !== 'refuse' && (
              <div className="flex gap-1">
                <button
                  onClick={() => handleActiver(user._id, user.type)}
                  className="flex items-center gap-0.5 sm:gap-1 px-1.5 sm:px-2 py-1 bg-green-600 text-white rounded text-xs hover:bg-green-700"
                >
                  <CheckCircle size={12} className="sm:w-3 sm:h-3" />
                  <span className="hidden sm:inline">Activer</span>
                </button>
                <button
                  onClick={() => handleRejeter(user._id, user.type)}
                  className="flex items-center gap-0.5 sm:gap-1 px-1.5 sm:px-2 py-1 bg-red-600 text-white rounded text-xs hover:bg-red-700"
                >
                  <XCircle size={12} className="sm:w-3 sm:h-3" />
                  <span className="hidden sm:inline">Rejeter</span>
                </button>
              </div>
            )}

            {user.estAccepte && (
              <span className="px-1.5 sm:px-2 py-1 bg-green-100 text-green-700 rounded text-xs font-medium whitespace-nowrap">
                ✓ Activé
              </span>
            )}
          </div>
        </td>
      </tr>
    );
  };

  // Modal de détails
  const DetailsModal = ({ user, onClose }) => {
    if (!user) return null;

    const formatDate = (dateString) => {
      if (!dateString) return 'Non disponible';
      return new Date(dateString).toLocaleString('fr-FR', {
        day: '2-digit',
        month: '2-digit',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      });
    };

    const getStatusColor = (status) => {
      switch(status) {
        case 'accepte': return 'bg-green-100 text-green-700 border-green-200';
        case 'refuse': return 'bg-red-100 text-red-700 border-red-200';
        case 'en_attente': return 'bg-yellow-100 text-yellow-700 border-yellow-200';
        default: return 'bg-gray-100 text-gray-700 border-gray-200';
      }
    };

    const renderCarteFiscale = () => {
      if (!user.photoCarteFiscale) return null;

      let imagePath = user.photoCarteFiscale;
      imagePath = imagePath.replace(/\\/g, '/').replace(/\/+/g, '/');
      if (!imagePath.startsWith('/')) imagePath = '/' + imagePath;

      const baseUrl = 'http://localhost:8000';
      const imageUrl = `${baseUrl}${imagePath}`;

      return (
        <div className="bg-gradient-to-br from-blue-50 to-indigo-50 rounded-xl p-5 border border-blue-100">
          <div className="flex items-center gap-2 mb-4">
            <div className="p-2 bg-blue-100 rounded-lg">
              <ImageIcon size={20} className="text-blue-600" />
            </div>
            <h3 className="font-semibold text-gray-800">Carte d'identification fiscale</h3>
          </div>
          
          <div className="bg-white rounded-lg border border-gray-200 overflow-hidden">
            <div className="p-4 bg-gray-50 border-b border-gray-200 flex justify-between items-center">
              <span className="text-sm font-medium text-gray-700">Document scanné</span>
              <span className="text-xs text-gray-500">
                {typeof user.photoCarteFiscale === 'string' 
                  ? `${Math.round(user.photoCarteFiscale.length / 1024)} KB` 
                  : 'Fichier disponible'}
              </span>
            </div>
            
            <div className="p-4">
              <div className="relative bg-gray-100 rounded-lg flex justify-center items-center min-h-[200px]">
                <img 
                  src={imageUrl}
                  alt="Carte fiscale"
                  className="max-w-full h-auto max-h-64 object-contain rounded-lg shadow-sm"
                  onError={(e) => {
                    e.target.onerror = null;
                    e.target.style.display = 'none';
                    
                    const parent = e.target.parentNode;
                    const fallbackDiv = document.createElement('div');
                    fallbackDiv.className = 'text-center py-6 px-4';
                    fallbackDiv.innerHTML = `
                      <div class="bg-red-50 p-4 rounded-lg">
                        <svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="#EF4444" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="mx-auto">
                          <circle cx="12" cy="12" r="10"></circle>
                          <line x1="12" y1="8" x2="12" y2="12"></line>
                          <line x1="12" y1="16" x2="12.01" y2="16"></line>
                        </svg>
                        <p class="text-red-600 mt-2 font-medium">Impossible de charger l'image</p>
                      </div>
                    `;
                    parent.appendChild(fallbackDiv);
                  }}
                />
              </div>
              
              <div className="flex gap-2 mt-4">
                <a 
                  href={imageUrl}
                  target="_blank" 
                  rel="noopener noreferrer"
                  className="flex-1 flex items-center justify-center gap-2 px-4 py-2.5 bg-blue-600 text-white rounded-lg text-sm hover:bg-blue-700 transition-colors"
                >
                  <ExternalLink size={16} />
                  <span>Ouvrir</span>
                </a>
                <a 
                  href={imageUrl}
                  download={`carte_fiscale_${user.nomMagasin || 'magasin'}.jpg`}
                  className="flex-1 flex items-center justify-center gap-2 px-4 py-2.5 bg-green-600 text-white rounded-lg text-sm hover:bg-green-700 transition-colors"
                >
                  <Download size={16} />
                  <span>Télécharger</span>
                </a>
              </div>
            </div>
          </div>
        </div>
      );
    };

    const InfoCard = ({ icon: Icon, title, children }) => (
      <div className="bg-white rounded-xl border border-gray-200 overflow-hidden shadow-sm hover:shadow-md transition-shadow">
        <div className="bg-gray-50 px-4 py-3 border-b border-gray-200 flex items-center gap-2">
          <div className="p-1.5 bg-blue-100 rounded-lg">
            <Icon size={18} className="text-blue-600" />
          </div>
          <h3 className="font-semibold text-gray-800">{title}</h3>
        </div>
        <div className="p-4">{children}</div>
      </div>
    );

    const InfoRow = ({ label, value, icon: Icon }) => (
      <div className="flex items-start gap-3 py-2 border-b border-gray-100 last:border-0">
        {Icon && <Icon size={16} className="text-gray-400 mt-0.5" />}
        <div className="flex-1">
          <span className="text-xs text-gray-500 block">{label}</span>
          <span className="text-sm font-medium text-gray-800">{value || 'Non renseigné'}</span>
        </div>
      </div>
    );

    return (
      <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
        <div className="bg-gray-50 rounded-xl w-full max-w-4xl max-h-[90vh] overflow-hidden shadow-2xl">
          <div className="sticky top-0 bg-white border-b px-6 py-4 flex justify-between items-center">
            <div>
              <h2 className="text-xl font-bold text-gray-800 flex items-center gap-2">
                <FileText size={24} className="text-blue-600" />
                Détails de l'utilisateur
              </h2>
              <div className="flex items-center gap-2 mt-1">
                <span className={`px-2 py-1 rounded-full text-xs font-medium border ${getStatusColor(user.statut)}`}>
                  {user.statut === 'accepte' ? 'Accepté' : user.statut === 'refuse' ? 'Rejeté' : 'En attente'}
                </span>
                <span className="text-sm text-gray-500">
                  {user.type === 'magasin' 
                    ? `${user.nomresponsable || ''} ${user.prenomresponsable || ''}` 
                    : `${user.nom || ''} ${user.prenom || ''}`}
                </span>
              </div>
            </div>
            <button onClick={onClose} className="p-2 hover:bg-gray-100 rounded-lg transition-colors">
              <X size={20} className="text-gray-500" />
            </button>
          </div>
          
          <div className="p-6 overflow-y-auto" style={{ maxHeight: 'calc(90vh - 80px)' }}>
            <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
              <div className="space-y-6">
                <InfoCard icon={User} title="Informations personnelles">
                  <InfoRow 
                    label="Nom complet" 
                    value={user.type === 'magasin' 
                      ? `${user.nomresponsable || ''} ${user.prenomresponsable || ''}`
                      : `${user.nom || ''} ${user.prenom || ''}`}
                    icon={User}
                  />
                  <InfoRow label="Email" value={user.email} icon={Mail} />
                  <InfoRow label="Téléphone" value={user.telephone || user.telephoneMagasin || 'Non renseigné'} icon={Phone} />
                </InfoCard>

                {(user.adresse || user.adresseMagasin) && (
                  <InfoCard icon={MapPin} title="Adresse">
                    <InfoRow label="Adresse" value={user.adresse || user.adresseMagasin} icon={MapPin} />
                  </InfoCard>
                )}

                <InfoCard icon={CheckSquare} title="Statut du compte">
                  <div className="space-y-3">
                    <div className="flex items-center justify-between">
                      <span className="text-sm text-gray-600">Accepté</span>
                      {user.estAccepte ? 
                        <span className="px-2 py-1 bg-green-100 text-green-700 rounded-full text-xs font-medium">Oui</span> :
                        <span className="px-2 py-1 bg-red-100 text-red-700 rounded-full text-xs font-medium">Non</span>
                      }
                    </div>
                    <div className="flex items-center justify-between">
                      <span className="text-sm text-gray-600">Vérifié</span>
                      {user.estVerifie ? 
                        <span className="px-2 py-1 bg-green-100 text-green-700 rounded-full text-xs font-medium">Oui</span> :
                        <span className="px-2 py-1 bg-yellow-100 text-yellow-700 rounded-full text-xs font-medium">Non</span>
                      }
                    </div>
                    <div className="flex items-center justify-between">
                      <span className="text-sm text-gray-600">Statut</span>
                      <span className={`px-2 py-1 rounded-full text-xs font-medium ${getStatusColor(user.statut)}`}>
                        {user.statut === 'accepte' ? 'Accepté' : user.statut === 'refuse' ? 'Rejeté' : 'En attente'}
                      </span>
                    </div>
                  </div>
                </InfoCard>
              </div>

              <div className="space-y-6">
                {user.type === 'medecin' && (
                  <>
                    <InfoCard icon={Briefcase} title="Informations professionnelles">
                      <InfoRow label="Spécialité" value={user.specialite} />
                      <InfoRow label="Adresse cabinet" value={user.adresseCabinet} />
                      <InfoRow label="Téléphone cabinet" value={user.telephoneCabinet} />
                    </InfoCard>
                    
                    {/* ✅ AJOUT : Section vérification annuaire */}
                    <div className="mt-4">
                      {getAnnuaireMessage(user)}
                    </div>
                  </>
                )}

                {user.type === 'magasin' && (
                  <>
                    <InfoCard icon={Store} title="Informations boutique">
                      <InfoRow label="Nom boutique" value={user.nomMagasin} />
                      <InfoRow label="Produits actifs" value={user.produitsActifs?.toString() || '0'} />
                    </InfoCard>
                    {renderCarteFiscale()}
                  </>
                )}

                <InfoCard icon={Calendar} title="Dates importantes">
                  <InfoRow label="Date d'inscription" value={formatDate(user.dateInscription)} />
                  <InfoRow label="Créé le" value={formatDate(user.createdAt)} />
                  <InfoRow label="Mis à jour le" value={formatDate(user.updatedAt)} />
                </InfoCard>
              </div>
            </div>

            <div className="mt-6 flex justify-end gap-3">
              {user.estVerifie && !user.estAccepte && user.statut !== 'refuse' && (
                <>
                  <button
                    onClick={() => { handleActiver(user._id, user.type); onClose(); }}
                    className="flex items-center gap-2 px-4 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700 transition-colors"
                  >
                    <CheckCircle size={18} />
                    <span>Activer ce compte</span>
                  </button>
                  <button
                    onClick={() => { handleRejeter(user._id, user.type); onClose(); }}
                    className="flex items-center gap-2 px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700 transition-colors"
                  >
                    <XCircle size={18} />
                    <span>Rejeter ce compte</span>
                  </button>
                </>
              )}
              <button onClick={onClose} className="px-4 py-2 bg-gray-200 text-gray-700 rounded-lg hover:bg-gray-300 transition-colors">
                Fermer
              </button>
            </div>
          </div>
        </div>
      </div>
    );
  };

  return (
    <div className="min-h-screen bg-gray-100 flex relative">
      {mobileSidebarOpen && (
        <div 
          className="fixed inset-0 bg-black bg-opacity-50 z-20 md:hidden"
          onClick={() => setMobileSidebarOpen(false)}
        />
      )}

      <div className={`
        fixed md:relative z-30 h-full bg-white shadow-lg transition-all duration-300
        ${sidebarOpen ? 'w-64' : 'w-20'}
        ${mobileSidebarOpen ? 'left-0' : '-left-64 md:left-0'}
      `}>
        <div className="p-4 border-b">
          <div className="font-bold text-xl text-gray-800 text-center">
            {sidebarOpen ? 'AllergoCare' : 'AC'}
          </div>
        </div>
        
        <div className="flex-1 py-2 overflow-y-auto">
          <button onClick={() => { setActiveTab('tous'); setMobileSidebarOpen(false); }} 
            className={`w-full flex items-center px-4 py-2.5 ${activeTab === 'tous' ? 'bg-blue-50 text-blue-600 border-r-3 border-blue-600' : 'text-gray-600 hover:bg-gray-50'}`}>
            <LayoutDashboard size={18} />
            {sidebarOpen && <span className="ml-3 text-sm">Dashboard</span>}
          </button>
          
          <button onClick={() => { setActiveTab('medecins'); setMobileSidebarOpen(false); }}
            className={`w-full flex items-center px-4 py-2.5 ${activeTab === 'medecins' ? 'bg-blue-50 text-blue-600 border-r-3 border-blue-600' : 'text-gray-600 hover:bg-gray-50'}`}>
            <Stethoscope size={18} />
            {sidebarOpen && <span className="ml-3 flex-1 text-left text-sm">Médecins</span>}
            {sidebarOpen && (
              <span className="bg-gray-200 text-gray-600 px-1.5 py-0.5 rounded-full text-xs">
                {safeUsers.medecins.length}
                {pendingRequests.medecins > 0 && (
                  <span className="ml-1 bg-yellow-500 text-white px-1 rounded-full text-xs">
                    {pendingRequests.medecins}
                  </span>
                )}
              </span>
            )}
          </button>
          
          <button onClick={() => { setActiveTab('magasins'); setMobileSidebarOpen(false); }}
            className={`w-full flex items-center px-4 py-2.5 ${activeTab === 'magasins' ? 'bg-blue-50 text-blue-600 border-r-3 border-blue-600' : 'text-gray-600 hover:bg-gray-50'}`}>
            <Store size={18} />
            {sidebarOpen && <span className="ml-3 flex-1 text-left text-sm">Magasins</span>}
            {sidebarOpen && (
              <span className="bg-gray-200 text-gray-600 px-1.5 py-0.5 rounded-full text-xs">
                {safeUsers.magasins.length}
                {pendingRequests.magasins > 0 && (
                  <span className="ml-1 bg-yellow-500 text-white px-1 rounded-full text-xs">
                    {pendingRequests.magasins}
                  </span>
                )}
              </span>
            )}
          </button>
          
          <button onClick={() => { setActiveTab('personnes'); setMobileSidebarOpen(false); }}
            className={`w-full flex items-center px-4 py-2.5 ${activeTab === 'personnes' ? 'bg-green-50 text-green-600 border-r-3 border-green-600' : 'text-gray-600 hover:bg-gray-50'}`}>
            <User size={18} />
            {sidebarOpen && <span className="ml-3 flex-1 text-left text-sm">Personnes</span>}
            {sidebarOpen && <span className="bg-gray-200 text-gray-600 px-1.5 py-0.5 rounded-full text-xs">{safeUsers.personnes.length}</span>}
          </button>
        </div>

        <div className="p-4 border-t">
          <button 
            onClick={() => { setShowProfile(true); setMobileSidebarOpen(false); }}
            className="w-full bg-gradient-to-r from-blue-600 to-green-600 hover:from-blue-700 hover:to-green-700 text-white font-medium py-2.5 px-3 rounded-lg flex items-center justify-center gap-2 transition-all shadow-md"
          >
            <Settings size={18} />
            {sidebarOpen && <span>Mon Profil</span>}
          </button>
          
          {sidebarOpen && (
            <div className="mt-2 text-xs text-gray-500 text-center truncate">
              {adminProfile?.email || 'admin@test.com'}
            </div>
          )}
        </div>

        <button 
          onClick={() => setSidebarOpen(!sidebarOpen)}
          className="absolute -right-3 top-20 bg-white border rounded-full p-1 shadow-md hidden md:block"
        >
          <ChevronRight size={14} className={`transform transition-transform ${!sidebarOpen && 'rotate-180'}`} />
        </button>
      </div>

      <div className="flex-1 overflow-auto">
        <div className="bg-white shadow-sm p-3 sm:p-4 flex justify-between items-center sticky top-0 z-10">
          <div className="flex items-center gap-2">
            <button 
              onClick={() => setMobileSidebarOpen(true)}
              className="p-2 hover:bg-gray-100 rounded-lg md:hidden"
            >
              <Menu size={20} />
            </button>
            <h1 className="text-lg sm:text-xl font-bold text-gray-800">Dashboard Admin</h1>
          </div>
          <div className="flex gap-1 sm:gap-2">
            <NotificationBell />
            
            <button onClick={rafraichir} className="p-1.5 sm:p-2 hover:bg-gray-100 rounded">
              <RefreshCw size={16} className={refreshing ? 'animate-spin' : ''} />
            </button>
            <button onClick={() => setShowProfile(true)} className="p-1.5 sm:p-2 hover:bg-gray-100 rounded md:hidden">
              <Settings size={16} />
            </button>
            <button onClick={() => { localStorage.removeItem('token'); navigate('/'); }}
              className="flex items-center gap-1 px-2 sm:px-3 py-1.5 bg-red-500 text-white rounded text-xs sm:text-sm hover:bg-red-600">
              <LogOut size={14} />
              <span className="hidden sm:inline">Déconnexion</span>
            </button>
          </div>
        </div>

        <div className="p-3 sm:p-4">
          <div className="grid grid-cols-2 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4 mb-4 sm:mb-6">
            {stats.map((stat, index) => (
              <div key={index} className="bg-white rounded-lg shadow p-3 sm:p-4">
                <div className="flex items-center justify-between">
                  <div>
                    <p className="text-xs text-gray-500">{stat.label}</p>
                    <p className="text-xl sm:text-2xl font-bold text-gray-800">{stat.value}</p>
                  </div>
                  <div className={`bg-gradient-to-r ${stat.color} p-2 sm:p-3 rounded-lg text-white`}>
                    <stat.icon size={16} className="sm:w-5 sm:h-5" />
                  </div>
                </div>
              </div>
            ))}
          </div>

          <div className="bg-white rounded-lg shadow overflow-hidden">
            <div className="px-3 sm:px-4 py-2 sm:py-3 bg-gray-50 border-b flex justify-between items-center">
              <h2 className="font-medium text-sm sm:text-base text-gray-700">
                {activeTab === 'tous' && 'Tous les utilisateurs'}
                {activeTab === 'medecins' && 'Médecins'}
                {activeTab === 'magasins' && 'Magasins'}
                {activeTab === 'personnes' && 'Personnes allergiques'}
              </h2>
              <span className="px-2 py-0.5 bg-blue-100 text-blue-600 rounded-full text-xs">
                {filteredUsers.length} utilisateur(s)
                {activeTab === 'tous' && pendingRequests.total > 0 && (
                  <span className="ml-1 bg-yellow-500 text-white px-1.5 py-0.5 rounded-full text-xs">
                    {pendingRequests.total} en attente
                  </span>
                )}
              </span>
            </div>

            <div className="overflow-x-auto">
              <table className="w-full min-w-[600px] sm:min-w-full">
                <thead className="bg-gray-100">
                  <tr>
                    <th className="px-2 sm:px-4 py-2 text-left text-xs font-medium text-gray-600">Utilisateur</th>
                    <th className="px-2 sm:px-4 py-2 text-left text-xs font-medium text-gray-600">Type / Statut</th>
                    <th className="px-2 sm:px-4 py-2 text-left text-xs font-medium text-gray-600">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {filteredUsers.length > 0 ? (
                    filteredUsers.map(user => <UserRow key={user._id} user={user} />)
                  ) : (
                    <tr>
                      <td colSpan="3" className="px-4 py-6 text-center text-gray-500">
                        <AlertCircle className="mx-auto mb-1" size={32} />
                        <p className="text-sm">Aucun utilisateur trouvé</p>
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          </div>
        </div>
      </div>

      <ProfileModal 
        show={showProfile}
        onClose={() => setShowProfile(false)}
        adminProfile={adminProfile}
        profileForm={profileForm}
        setProfileForm={setProfileForm}
        handleUpdateProfile={handleUpdateProfile}
        updating={updating}
      />
      
      {showDetails && <DetailsModal user={selectedUser} onClose={() => setShowDetails(false)} />}
    </div>
  );
};

export default AdminDashboard;