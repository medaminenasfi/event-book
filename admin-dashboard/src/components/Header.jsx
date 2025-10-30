import React from 'react'
import { logout } from '../services/auth'

export default function Header(){
  return (
    <header className="flex items-center justify-between p-4 bg-white border-b">
      <div className="text-lg font-medium">Admin Dashboard</div>
      <div>
        <button className="px-3 py-1 bg-red-500 text-white rounded" onClick={() => { logout(); window.location.href = '/login'; }}>Logout</button>
      </div>
    </header>
  )
}
