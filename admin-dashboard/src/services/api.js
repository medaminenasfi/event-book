import axios from 'axios'

const api = axios.create({
  baseURL: import.meta.env.VITE_API_BASE || 'http://localhost:4000',
  headers: { 'Content-Type': 'application/json' }
})

api.interceptors.request.use(config => {
  try{
    const token = localStorage.getItem('token')
    if (token) config.headers.Authorization = `Bearer ${token}`
  }catch(e){}
  return config
})

export default api
