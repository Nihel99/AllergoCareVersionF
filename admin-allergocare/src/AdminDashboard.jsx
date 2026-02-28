import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { useNavigate } from 'react-router-dom';
import { 
  LayoutDashboard, Users, Stethoscope, Store, 
  LogOut, XCircle, Eye,
  Menu, X, RefreshCw, ChevronRight,
  User, ShoppingBag, GraduationCap,
  UserCircle, Briefcase, MapPin, Phone,
  Tag, FileText, AlertCircle
} from 'lucide-react';

const AdminDashboard = () => {
  const [users, setUsers] = useState({ magasins: [], medecins: [], personnes: [], total: 0 });
  const [loading, setLoading] = useState(true);
  const [selectedUser, setSelectedUser] = useState(null);
  const [showDetails, setShowDetails] = useState(false);
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [activeTab, setActiveTab] = useState('tous');
  const [refreshing, setRefreshing] = useState(false);
  const navigate = useNavigate();

  // Palette de couleurs
  const colors = {
    vert: '#4CAF86',
    bleu: '#50A5D5',
    jaune: '#FBD85C'
  };

  useEffect(() => {
    fetchUsers();
  }, []);

  const fetchUsers = async () => {
    try {
      const response = await axios.get('http://localhost:8000/api/admin/utilisateurs', {
        headers: { Authorization: `Bearer ${localStorage.getItem('token')}` }
      });
      setUsers(response.data);
      setLoading(false);
    } catch (error) {
      if (error.response?.status === 401) {
        localStorage.removeItem('token');
        navigate('/');
      }
      setLoading(false);
    }
  };

  const handleRejeter = async (id, type) => {
    if (!window.confirm("⚠️ Êtes-vous sûr de vouloir supprimer cet utilisateur ?")) {
        return;
    }
    
    try {
      await axios.put('http://localhost:8000/api/admin/valider-utilisateur', {
        id, type, action: 'rejeter'
      }, {
        headers: { Authorization: `Bearer ${localStorage.getItem('token')}` }
      });
      fetchUsers();
    } catch (error) {
      alert("❌ Erreur lors de la suppression");
    }
  };

  const rafraichir = async () => {
    setRefreshing(true);
    await fetchUsers();
    setRefreshing(false);
  };

  // Fusionner tous les utilisateurs
  const allUsers = [
    ...users.magasins.map(u => ({...u, type: 'magasin'})),
    ...users.medecins.map(u => ({...u, type: 'medecin'})),
    ...users.personnes.map(u => ({...u, type: 'personne'}))
  ];

  // Filtrer les utilisateurs selon l'onglet actif
  const getFilteredUsers = () => {
    switch(activeTab) {
      case 'medecins':
        return allUsers.filter(u => u.type === 'medecin');
      case 'magasins':
        return allUsers.filter(u => u.type === 'magasin');
      case 'personnes':
        return allUsers.filter(u => u.type === 'personne');
      default:
        return allUsers;
    }
  };

  const filteredUsers = getFilteredUsers();

  const stats = [
    { label: 'Total Utilisateurs', value: users.total, icon: Users, color: 'bg-gradient-to-r from-gray-700 to-gray-800' },
    { label: 'Médecins', value: users.medecins.length, icon: Stethoscope, color: 'bg-gradient-to-r from-[#50A5D5] to-[#3B82F6]' },
    { label: 'Magasins', value: users.magasins.length, icon: Store, color: 'bg-gradient-to-r from-[#50A5D5] to-[#2563EB]' },
    { label: 'Personnes allergiques', value: users.personnes.length, icon: User, color: 'bg-gradient-to-r from-[#4CAF86] to-[#2E7D32]' }
  ];

  const StatCard = ({ stat }) => (
    <div className="bg-white rounded-xl shadow-lg p-6 hover:shadow-xl transition-all duration-300 border border-gray-100 transform hover:-translate-y-1">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm text-gray-500 font-medium mb-1">{stat.label}</p>
          <p className="text-3xl font-bold text-gray-800">{stat.value}</p>
        </div>
        <div className={`${stat.color} p-4 rounded-xl text-white shadow-md`}>
          <stat.icon size={24} />
        </div>
      </div>
    </div>
  );

  const ActionButton = ({ onClick, icon: Icon, label, color }) => (
    <button
      onClick={onClick}
      className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-medium transition-all duration-200 hover:shadow-md"
      style={{
        backgroundColor: color + '15',
        color: color,
        border: `1px solid ${color}30`
      }}
      onMouseEnter={(e) => e.currentTarget.style.backgroundColor = color + '30'}
      onMouseLeave={(e) => e.currentTarget.style.backgroundColor = color + '15'}
    >
      <Icon size={14} />
      <span>{label}</span>
    </button>
  );

  const UserRow = ({ user }) => {
    const getTypeStyle = () => {
      switch(user.type) {
        case 'medecin':
          return { bg: '#50A5D5', label: 'Médecin' };
        case 'magasin':
          return { bg: '#50A5D5', label: 'Magasin' };
        case 'personne':
          return { bg: '#4CAF86', label: 'Personne allergique' };
        default:
          return { bg: '#6B7280', label: 'Inconnu' };
      }
    };

    const typeStyle = getTypeStyle();

    return (
      <tr className="hover:bg-gray-50 transition-colors border-b border-gray-100 group">
        <td className="px-4 py-4">
          <div className="flex items-center gap-3">
            <div 
              className="w-10 h-10 rounded-xl flex items-center justify-center text-white shadow-md"
              style={{ backgroundColor: typeStyle.bg }}
            >
              {user.type === 'medecin' && <Stethoscope size={18} />}
              {user.type === 'magasin' && <Store size={18} />}
              {user.type === 'personne' && <User size={18} />}
            </div>
            <div>
              <p className="font-semibold text-gray-800">
                {user.type === 'magasin' 
                  ? `${user.nomresponsable || ''} ${user.prenomresponsable || ''}`
                  : `${user.nom || ''} ${user.prenom || ''}`
                }
              </p>
              <p className="text-xs text-gray-500 flex items-center gap-1 mt-0.5">
                <span className="w-1.5 h-1.5 rounded-full" style={{ backgroundColor: typeStyle.bg }}></span>
                {user.email}
              </p>
            </div>
          </div>
        </td>
        <td className="px-4 py-4">
          <span 
            className="text-xs px-3 py-1.5 rounded-full font-medium"
            style={{
              backgroundColor: typeStyle.bg + '15',
              color: typeStyle.bg,
              border: `1px solid ${typeStyle.bg}30`
            }}
          >
            {typeStyle.label}
          </span>
        </td>
        <td className="px-4 py-4">
          <div className="bg-gray-50 p-2 rounded-lg border border-gray-100">
            {user.type === 'medecin' && (
              <div className="space-y-1">
                <p className="text-xs text-gray-600"><span className="font-medium">Spécialité:</span> {user.specialite}</p>
                <p className="text-xs text-gray-600"><span className="font-medium">Tél:</span> {user.telephoneCabinet}</p>
              </div>
            )}
            {user.type === 'magasin' && (
              <div className="space-y-1">
                <p className="text-xs text-gray-600"><span className="font-medium">Boutique:</span> {user.nomBoutique}</p>
                <p className="text-xs text-gray-600"><span className="font-medium">Type:</span> {user.typeMagasin}</p>
              </div>
            )}
            {user.type === 'personne' && (
              <div className="space-y-1">
                <p className="text-xs text-gray-600">
                  <span className="font-medium">Allergies:</span>{' '}
                  {user.allergies?.length > 0 
                    ? user.allergies.slice(0, 2).join(', ') + (user.allergies.length > 2 ? '...' : '')
                    : 'Aucune'}
                </p>
              </div>
            )}
          </div>
        </td>
        <td className="px-4 py-4">
          <div className="flex items-center gap-2">
            <ActionButton
              onClick={() => { setSelectedUser(user); setShowDetails(true); }}
              icon={Eye}
              label="Détails"
              color="#50A5D5"
            />
            
            {user.type !== 'personne' && (
              <ActionButton
                onClick={() => handleRejeter(user._id, user.type)}
                icon={XCircle}
                label="Rejeter"
                color="#EF4444"
              />
            )}
          </div>
        </td>
      </tr>
    );
  };

  const DetailsModal = ({ user, onClose }) => {
    if (!user) return null;

    return (
      <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
        <div className="bg-white rounded-2xl max-w-2xl w-full max-h-[90vh] overflow-y-auto shadow-2xl">
          <div className="p-6">
            <div className="flex justify-between items-center mb-6">
              <h2 className="text-2xl font-bold text-gray-800 flex items-center gap-2">
                <div 
                  className="w-8 h-8 rounded-lg flex items-center justify-center text-white"
                  style={{ 
                    backgroundColor: user.type === 'personne' ? '#4CAF86' : '#50A5D5'
                  }}
                >
                  {user.type === 'medecin' && <Stethoscope size={16} />}
                  {user.type === 'magasin' && <Store size={16} />}
                  {user.type === 'personne' && <User size={16} />}
                </div>
                Détails complets
              </h2>
              <button onClick={onClose} className="text-gray-400 hover:text-gray-600">
                <X size={24} />
              </button>
            </div>

            <div className="space-y-4">
              <div className="grid grid-cols-2 gap-4">
                {Object.entries(user).map(([key, value]) => {
                  if (['_id', '__v', 'motDePasse', 'codeOTP', 'expirationOTP', 'type'].includes(key)) return null;
                  return (
                    <div key={key} className="bg-gray-50 p-4 rounded-xl border border-gray-100">
                      <p className="text-xs text-gray-400 uppercase tracking-wider mb-1">{key}</p>
                      <p className="text-sm font-medium text-gray-800 break-words">
                        {Array.isArray(value) ? (
                          <div className="flex flex-wrap gap-1">
                            {value.map((v, i) => (
                              <span key={i} className="px-2 py-1 bg-white rounded-lg text-xs border border-gray-200">
                                {v}
                              </span>
                            ))}
                          </div>
                        ) : String(value)}
                      </p>
                    </div>
                  );
                })}
              </div>
            </div>
          </div>
        </div>
      </div>
    );
  };

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="text-center">
          <div className="animate-spin rounded-full h-16 w-16 border-4 border-[#50A5D5] border-t-transparent mx-auto mb-4"></div>
          <p className="text-gray-600 font-medium">Chargement du tableau de bord...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50 flex">
      {/* Sidebar */}
      <div className={`${sidebarOpen ? 'w-64' : 'w-20'} bg-white border-r border-gray-200 transition-all duration-300 flex flex-col shadow-lg`}>
        {/* Logo - Nouvelle version avec cercle */}
        <div className="p-6 border-b border-gray-200 flex justify-center">
          <div className={`flex ${!sidebarOpen ? 'justify-center' : 'flex-col items-center'}`}>
            {/* Logo en cercle */}
            <div className="w-32 h-32 rounded-full overflow-hidden border-4 border-white shadow-xl transform hover:scale-105 transition-transform duration-300 bg-white mb-3"
                 style={{ 
                   boxShadow: `0 20px 30px -5px ${colors.bleu}40`
                 }}>
              <img 
                src="../src/assets/alergo1.png" 
                alt="AllergoCare Logo" 
                className="w-full h-full p-1 object-contain" 
                onError={(e) => {
                  e.target.onerror = null;
                  e.target.src = 'https://via.placeholder.com/128?text=AC';
                }}
              />
            </div>
            {/* Texte du logo (visible seulement quand sidebar ouverte) */}
            {sidebarOpen && (
              <>

                <p className="text-xs text-gray-500 mt-1 text-center">Administration</p>
              </>
            )}
          </div>
        </div>

        {/* Menu */}
        <nav className="flex-1 p-4 space-y-1">
          <SidebarItem 
            icon={LayoutDashboard} 
            label="Dashboard" 
            active={activeTab === 'tous'}
            open={sidebarOpen}
            onClick={() => setActiveTab('tous')}
            color="#50A5D5"
          />
          <SidebarItem 
            icon={Users} 
            label="Utilisateurs" 
            active={activeTab === 'tous'}
            open={sidebarOpen}
            onClick={() => setActiveTab('tous')}
            color="#50A5D5"
          />
          <SidebarItem 
            icon={Stethoscope} 
            label="Médecins" 
            active={activeTab === 'medecins'}
            open={sidebarOpen}
            onClick={() => setActiveTab('medecins')}
            color="#50A5D5"
            count={users.medecins.length}
          />
          <SidebarItem 
            icon={Store} 
            label="Magasins" 
            active={activeTab === 'magasins'}
            open={sidebarOpen}
            onClick={() => setActiveTab('magasins')}
            color="#50A5D5"
            count={users.magasins.length}
          />
          <SidebarItem 
            icon={User} 
            label="Personnes allergiques" 
            active={activeTab === 'personnes'}
            open={sidebarOpen}
            onClick={() => setActiveTab('personnes')}
            color="#4CAF86"
            count={users.personnes.length}
          />
        </nav>

        {/* Admin info */}
        <div className="p-4 border-t border-gray-200 bg-gray-50">
          <div className={`flex items-center ${!sidebarOpen && 'justify-center'}`}>
            <div className="w-8 h-8 rounded-lg flex items-center justify-center text-white font-bold shadow-md"
                 style={{ background: 'linear-gradient(135deg, #4CAF86 0%, #50A5D5 100%)' }}>
              A
            </div>
            {sidebarOpen && (
              <div className="ml-3">
                <p className="text-sm font-semibold text-gray-700">Administrateur</p>
                <p className="text-xs text-gray-500">admin@allergocare.com</p>
              </div>
            )}
          </div>
        </div>

        {/* Toggle sidebar button */}
        <button 
          onClick={() => setSidebarOpen(!sidebarOpen)}
          className="absolute -right-3 top-32 bg-white border border-gray-200 rounded-full p-1.5 shadow-md hover:shadow-lg transition-all"
          style={{ color: '#50A5D5' }}
        >
          <ChevronRight size={14} className={`transform transition-transform ${!sidebarOpen && 'rotate-180'}`} />
        </button>
      </div>

      {/* Main Content */}
      <div className="flex-1">
        {/* Header */}
        <header className="bg-white border-b border-gray-200 sticky top-0 z-10 shadow-sm">
          <div className="px-6 py-4 flex justify-between items-center">
            <h1 className="text-2xl font-bold text-gray-800">Tableau de bord</h1>
            <div className="flex items-center gap-3">
              <button 
                onClick={rafraichir} 
                className="p-2 text-gray-600 hover:bg-gray-100 rounded-lg transition-colors"
                disabled={refreshing}
                style={{ color: refreshing ? '#FBD85C' : '#50A5D5' }}
              >
                <RefreshCw size={18} className={refreshing ? 'animate-spin' : ''} />
              </button>
              <button
                onClick={() => { localStorage.removeItem('token'); navigate('/'); }}
                className="flex items-center gap-2 px-4 py-2 text-white rounded-lg transition-colors shadow-md hover:shadow-lg"
                style={{ background: 'linear-gradient(135deg, #EF4444 0%, #DC2626 100%)' }}
              >
                <LogOut size={18} />
                <span className="hidden sm:inline font-medium">Déconnexion</span>
              </button>
            </div>
          </div>
        </header>

        {/* Content */}
        <main className="p-6">
          {/* Stats Cards */}
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
            {stats.map((stat, index) => (
              <StatCard key={index} stat={stat} />
            ))}
          </div>

          {/* Users Table */}
          <div className="bg-white rounded-xl shadow-lg border border-gray-200 overflow-hidden">
            <div className="px-6 py-4 border-b border-gray-200 bg-gray-50 flex justify-between items-center">
              <h2 className="font-semibold text-gray-700">
                {activeTab === 'tous' && 'Tous les utilisateurs'}
                {activeTab === 'medecins' && 'Liste des médecins'}
                {activeTab === 'magasins' && 'Liste des magasins'}
                {activeTab === 'personnes' && 'Liste des personnes allergiques'}
              </h2>
              <span 
                className="text-xs px-3 py-1.5 rounded-full font-medium"
                style={{
                  backgroundColor: activeTab === 'personnes' ? '#4CAF8615' : '#50A5D515',
                  color: activeTab === 'personnes' ? '#4CAF86' : '#50A5D5',
                  border: `1px solid ${activeTab === 'personnes' ? '#4CAF8630' : '#50A5D530'}`
                }}
              >
                {filteredUsers.length} utilisateur(s)
              </span>
            </div>

            <div className="overflow-x-auto">
              <table className="w-full">
                <thead className="bg-gray-50">
                  <tr>
                    <th className="px-4 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">Utilisateur</th>
                    <th className="px-4 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">Type</th>
                    <th className="px-4 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">Détail</th>
                    <th className="px-4 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {filteredUsers.length > 0 ? (
                    filteredUsers.map(user => (
                      <UserRow key={user._id} user={user} />
                    ))
                  ) : (
                    <tr>
                      <td colSpan="4" className="px-4 py-12 text-center text-gray-500">
                        <AlertCircle size={48} className="mx-auto text-gray-300 mb-3" />
                        <p className="text-lg font-medium">Aucun utilisateur trouvé</p>
                        <p className="text-sm text-gray-400">Les données apparaîtront ici une fois que des utilisateurs seront inscrits</p>
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          </div>
        </main>
      </div>

      {/* Modal détails */}
      {showDetails && <DetailsModal user={selectedUser} onClose={() => setShowDetails(false)} />}
    </div>
  );
};

const SidebarItem = ({ icon: Icon, label, active, open, onClick, color, count }) => (
  <button
    onClick={onClick}
    className={`w-full flex items-center ${open ? 'px-3' : 'px-0 justify-center'} py-2.5 rounded-lg transition-all duration-200 group`}
    style={{
      backgroundColor: active ? color + '15' : 'transparent',
      color: active ? color : '#4B5563'
    }}
  >
    <Icon size={20} className={!active ? 'group-hover:text-gray-900' : ''} />
    {open && (
      <>
        <span className="ml-3 flex-1 text-left text-sm font-medium">{label}</span>
        {count !== undefined && (
          <span 
            className="text-xs px-2 py-0.5 rounded-full"
            style={{
              backgroundColor: active ? color + '30' : '#F3F4F6',
              color: active ? color : '#6B7280'
            }}
          >
            {count}
          </span>
        )}
      </>
    )}
  </button>
);

export default AdminDashboard;