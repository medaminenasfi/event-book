import React from 'react'
import { NavLink } from 'react-router-dom'

export default function Sidebar() {
  return (
    <aside className="w-64 bg-white border-r hidden md:block">
      <div className="p-4 font-bold text-xl">Eventify Admin</div>
      <nav className="p-4">
        <ul>
          <li className="mb-2"><NavLink to="/" className={({isActive}) => isActive ? 'text-indigo-600 font-semibold' : ''}>Dashboard</NavLink></li>
          <li className="mb-2"><NavLink to="/events" className={({isActive}) => isActive ? 'text-indigo-600 font-semibold' : ''}>Events</NavLink></li>
          <li className="mb-2"><NavLink to="/users" className={({isActive}) => isActive ? 'text-indigo-600 font-semibold' : ''}>Users</NavLink></li>
        </ul>
      </nav>
    </aside>
  )
}
