import React from 'react'
import ReactDOM from 'react-dom/client'
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom'
import LoginAdmin from './LoginAdmin.jsx' // Créez ce fichier avec le code précédent
import AdminDashboard from './AdminDashboard.jsx'
import './index.css'

// Composant pour protéger les routes admin
const ProtectedRoute = ({ children }) => {
  const token = localStorage.getItem('token');
  // Vous devriez aussi vérifier si le type est bien 'admin' dans le token
  return token ? children : <Navigate to="/" />;
};

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<LoginAdmin />} />
        <Route path="/admin/dashboard" element={
          <ProtectedRoute>
            <AdminDashboard />
          </ProtectedRoute>
        } />
      </Routes>
    </BrowserRouter>
  </React.StrictMode>,
)