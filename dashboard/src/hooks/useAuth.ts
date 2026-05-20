import { useMutation, useQuery } from '@tanstack/react-query'
import { isAxiosError } from 'axios'
import { useNavigate } from 'react-router-dom'
import { authApi } from '../api/auth.api'
import { useAuthStore } from '../store/authStore'
import { queryClient } from '../utils/queryClient'
import { toast } from './useToast'
import type { LoginRequest } from '../types'

const getApiErrorMessage = (error: unknown, fallback: string) => {
  if (!isAxiosError(error)) {
    return fallback
  }

  const payload = error.response?.data as { message?: string; error?: string } | undefined
  return payload?.message ?? payload?.error ?? fallback
}

export const useLogin = () => {
  const navigate = useNavigate()
  const login = useAuthStore((state) => state.login)

  return useMutation({
    mutationFn: (payload: LoginRequest) => authApi.login(payload),
    onSuccess: (response) => {
      login(response)
      toast.success('Connexion reussie', `Bienvenue ${response.user.fullName}`)
      navigate('/dashboard')
    },
    onError: (error) => {
      const message = getApiErrorMessage(error, 'Identifiants invalides.')

      toast.error('Connexion impossible', message)
    },
  })
}

export const useLogout = () => {
  const navigate = useNavigate()
  const logout = useAuthStore((state) => state.logout)

  return useMutation({
    mutationFn: authApi.logout,
    onSuccess: () => {
      logout()
      queryClient.clear()
      toast.success('Deconnexion reussie')
      navigate('/login', { replace: true })
    },
    onError: () => {
      logout()
      queryClient.clear()
      toast.success('Deconnexion reussie')
      navigate('/login', { replace: true })
    },
  })
}

export const useMe = () =>
  useQuery({
    queryKey: ['auth', 'me'],
    queryFn: authApi.me,
    staleTime: 60_000,
  })
