import api from './api'

export async function login(email, password){
  // backend exposes /api/auth/login; use that endpoint
  const res = await api.post('/api/auth/login', { email, password })
  const token = res.data.token
  localStorage.setItem('token', token)
  return token
}

export function logout(){
  localStorage.removeItem('token')
}

export function getToken(){
  return localStorage.getItem('token')
}
