import { useMutation, useQuery } from '@tanstack/react-query'
import { usersApi } from '../api/users.api'
import { queryClient } from '../utils/queryClient'
import { toast } from './useToast'
import type { UserStatus, UsersQueryParams } from '../types'

export const useUsers = (params: UsersQueryParams) =>
  useQuery({
    queryKey: ['users', params],
    queryFn: () => usersApi.list(params),
    placeholderData: (previousData) => previousData,
  })

export const useUserDetail = (id: number | null) =>
  useQuery({
    queryKey: ['users', 'detail', id],
    queryFn: () => usersApi.getById(id as number),
    enabled: id !== null,
  })

export const useUpdateUserStatus = () =>
  useMutation({
    mutationFn: ({ id, status, reason }: { id: number; status: UserStatus; reason?: string }) =>
      usersApi.updateStatus(id, status, reason),
    onSuccess: () => {
      toast.success('Statut utilisateur mis a jour')
      queryClient.invalidateQueries({ queryKey: ['users'] })
      queryClient.invalidateQueries({ queryKey: ['dashboard'] })
    },
    onError: () => {
      toast.error('Impossible de mettre a jour le statut utilisateur')
    },
  })

export const useDeleteUser = () =>
  useMutation({
    mutationFn: (id: number) => usersApi.delete(id),
    onSuccess: () => {
      toast.success('Utilisateur supprime avec succes')
      queryClient.invalidateQueries({ queryKey: ['users'] })
      queryClient.invalidateQueries({ queryKey: ['dashboard'] })
    },
    onError: () => {
      toast.error("La suppression de l'utilisateur a echoue")
    },
  })
