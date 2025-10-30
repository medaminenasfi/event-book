import React, { useEffect, useState } from 'react'
import api from '../services/api'

export default function UsersPage(){
  const [users, setUsers] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(()=>{ fetchUsers() }, [])
  async function fetchUsers(){
    setLoading(true)
    try{
      const res = await api.get('/api/admin/users')
      setUsers(res.data)
    }catch(err){ console.error(err) }
    setLoading(false)
  }

  return (
    <div>
      <h1 className="text-2xl font-bold mb-4">Users</h1>
      {loading ? <div>Loading...</div> : (
        <div className="space-y-2">
          {users.map(u=> (
            <div key={u.id} className="p-3 bg-white rounded shadow flex justify-between items-center">
              <div>
                <div className="font-semibold">{u.email}</div>
                <div className="text-sm text-gray-500">{u.name || '—'}</div>
              </div>
              <div className="text-sm text-gray-500">Tickets: {u.tickets_count ?? 0}</div>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}
