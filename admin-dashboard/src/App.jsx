import React from 'react'
import { Routes, Route, Navigate } from 'react-router-dom'
import Sidebar from './components/Sidebar'
import Header from './components/Header'
import Dashboard from './pages/Dashboard'
import EventsPage from './pages/EventsPage'
import UsersPage from './pages/UsersPage'
import LoginPage from './pages/LoginPage'
import { getToken, login as apiLogin } from './services/auth'
import { useEffect } from 'react'

function RequireAuth({ children }) {
  const token = getToken()
  if (!token) return <Navigate to="/login" replace />
  return children
}

export default function App() {
  // Auto-login in development if VITE_ADMIN_EMAIL and VITE_ADMIN_PASSWORD are set
  useEffect(() => {
    const tryAutoLogin = async () => {
      try {
        const token = getToken()
        if (!token && import.meta.env.VITE_ADMIN_EMAIL && import.meta.env.VITE_ADMIN_PASSWORD) {
          await apiLogin(import.meta.env.VITE_ADMIN_EMAIL, import.meta.env.VITE_ADMIN_PASSWORD)
          // reload to pick up authenticated state
          window.location.reload()
        }
      } catch (e) {
        // ignore
        console.error('Auto-login failed', e)
      }
    }
    tryAutoLogin()
  }, [])

  return (
    <div className="min-h-screen flex bg-gray-50">
      <Sidebar />
      <div className="flex-1">
        <Header />
        <main className="p-4">
          <Routes>
            <Route path="/login" element={<LoginPage />} />
            <Route path="/" element={<RequireAuth><Dashboard /></RequireAuth>} />
            <Route path="/events" element={<RequireAuth><EventsPage /></RequireAuth>} />
            <Route path="/users" element={<RequireAuth><UsersPage /></RequireAuth>} />
          </Routes>
        </main>
      </div>
    </div>
  )
}
