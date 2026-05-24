import { useMutation, useQuery } from '@tanstack/react-query'
import { categoriesApi } from '../api/categories.api'
import { queryClient } from '../utils/queryClient'
import { toast } from './useToast'
import type { CategoryFormValues } from '../types'

export const useCategories = () =>
  useQuery({
    queryKey: ['categories'],
    queryFn: categoriesApi.list,
    staleTime: 60_000,
  })

export const useCreateCategory = () =>
  useMutation({
    mutationFn: (payload: CategoryFormValues) => categoriesApi.create(payload),
    onSuccess: () => {
      toast.success('Categorie creee avec succes')
      queryClient.invalidateQueries({ queryKey: ['categories'] })
    },
    onError: () => {
      toast.error('Creation de categorie impossible')
    },
  })

export const useUpdateCategory = () =>
  useMutation({
    mutationFn: ({ id, payload }: { id: number; payload: CategoryFormValues }) =>
      categoriesApi.update(id, payload),
    onSuccess: () => {
      toast.success('Categorie mise a jour')
      queryClient.invalidateQueries({ queryKey: ['categories'] })
    },
    onError: () => {
      toast.error('Mise a jour de categorie impossible')
    },
  })

export const useDeleteCategory = () =>
  useMutation({
    mutationFn: (id: number) => categoriesApi.delete(id),
    onSuccess: () => {
      toast.success('Categorie supprimee')
      queryClient.invalidateQueries({ queryKey: ['categories'] })
    },
    onError: () => {
      toast.error('Suppression de categorie impossible')
    },
  })
