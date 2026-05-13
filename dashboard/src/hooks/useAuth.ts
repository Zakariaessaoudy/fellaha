import { useMutation, useQuery } from '@tanstack/react-query'
import { isAxiosError } from 'axios'
import { useNavigate } from 'react-router-dom'
import { authApi } from '../api/auth.api'
import { useAuthStore } from '../store/authStore'
import { toast } from './useToast'
import type { LoginRequest } from '../types'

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
      const message = isAxiosError(error)
        ? ((error.response?.data as { message?: string } | undefined)?.message ?? 'Identifiants invalides.')
        : 'Une erreur est survenue.'

      toast.error('Connexion impossible', message)
    },
  })
}

export const useMe = () =>
  useQuery({
    queryKey: ['auth', 'me'],
    queryFn: authApi.me,
    staleTime: 60_000,
  })
