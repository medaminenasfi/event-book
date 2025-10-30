import React, { useState } from 'react'
import api from '../services/api'

export default function EventForm({ onCreated, onCancel }){
  const [title, setTitle] = useState('')
  const [description, setDescription] = useState('')
  const [startTime, setStartTime] = useState('')
  const [price, setPrice] = useState(0)
  const [loading, setLoading] = useState(false)

  async function submit(e){
    e.preventDefault()
    setLoading(true)
    try{
      const res = await api.post('/api/events', { title, description, start_time: startTime, price })
      onCreated(res.data)
    }catch(err){
      alert('Create failed')
      console.error(err)
    }finally{ setLoading(false) }
  }

  return (
    <form onSubmit={submit} className="p-4 bg-white rounded shadow">
      <div className="mb-2"><input className="w-full p-2 border" placeholder="Title" value={title} onChange={e=>setTitle(e.target.value)} required/></div>
      <div className="mb-2"><textarea className="w-full p-2 border" placeholder="Description" value={description} onChange={e=>setDescription(e.target.value)} /></div>
      <div className="mb-2"><input className="w-full p-2 border" placeholder="Start time (ISO)" value={startTime} onChange={e=>setStartTime(e.target.value)} /></div>
      <div className="mb-2"><input type="number" className="w-full p-2 border" placeholder="Price" value={price} onChange={e=>setPrice(Number(e.target.value))} /></div>
      <div className="flex gap-2">
        <button className="px-3 py-1 bg-green-600 text-white rounded" disabled={loading}>{loading ? 'Creating...' : 'Create'}</button>
        <button type="button" className="px-3 py-1 bg-gray-300 rounded" onClick={onCancel}>Cancel</button>
      </div>
    </form>
  )
}
