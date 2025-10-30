import React, { useEffect, useState } from 'react'
import api from '../services/api'

export default function Dashboard(){
  const [stats, setStats] = useState({ users: 0, tickets: 0, revenue: 0 })
  const [loading, setLoading] = useState(true)

  useEffect(()=>{ load() }, [])
  async function load(){
    setLoading(true)
    try{
      const res = await api.get('/api/admin/stats')
      setStats(res.data)
    }catch(err){ console.error(err) }
    setLoading(false)
  }

  return (
    <div>
      <h1 className="text-2xl font-bold mb-4">Dashboard</h1>
      {loading ? <div>Loading...</div> : (
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div className="p-4 bg-white rounded shadow"> <div className="text-sm text-gray-500">Users</div><div className="text-2xl">{stats.users}</div></div>
          <div className="p-4 bg-white rounded shadow"> <div className="text-sm text-gray-500">Tickets Sold</div><div className="text-2xl">{stats.tickets}</div></div>
          <div className="p-4 bg-white rounded shadow"> <div className="text-sm text-gray-500">Revenue</div><div className="text-2xl">${stats.revenue}</div></div>
        </div>
      )}
    </div>
  )
}
