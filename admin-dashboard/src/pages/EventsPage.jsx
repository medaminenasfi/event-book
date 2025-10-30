import React, { useEffect, useState } from 'react'
import api from '../services/api'

export default function EventsPage(){
  const [events, setEvents] = useState([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)

  useEffect(()=>{ fetchEvents() }, [])
  async function fetchEvents(){
    setLoading(true)
    try{
      const res = await api.get('/api/events')
      setEvents(res.data)
    }catch(err){ console.error(err) }
    setLoading(false)
  }

  async function deleteEvent(id){
    if(!confirm('Delete event?')) return
    await api.delete(`/api/events/${id}`)
    fetchEvents()
  }

  function handleCreated(newEvent){
    setShowForm(false)
    fetchEvents()
  }

  return (
    <div>
      <div className="flex items-center justify-between mb-4">
        <h1 className="text-2xl font-bold">Events</h1>
        <button className="px-3 py-1 bg-green-600 text-white rounded" onClick={()=>setShowForm(true)}>New Event</button>
      </div>

      {showForm && (
        <div className="mb-4">
          <EventForm onCreated={handleCreated} onCancel={()=>setShowForm(false)} />
        </div>
      )}

      {loading ? <div>Loading...</div> : (
        <div className="space-y-2">
          {events.map(ev=> (
            <div key={ev.id} className="p-3 bg-white rounded shadow flex justify-between items-center">
              <div>
                <div className="font-semibold">{ev.title}</div>
                <div className="text-sm text-gray-500">{ev.start_time}</div>
              </div>
              <div className="flex items-center gap-2">
                <button className="px-2 py-1 bg-blue-500 text-white rounded">Edit</button>
                <button className="px-2 py-1 bg-red-500 text-white rounded" onClick={()=>deleteEvent(ev.id)}>Delete</button>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

// local import to avoid reordering applying patch
import EventForm from '../components/EventForm'
