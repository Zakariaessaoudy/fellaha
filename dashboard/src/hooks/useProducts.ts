import { useMutation, useQuery } from '@tanstack/react-query'
import { productsApi } from '../api/products.api'
import { queryClient } from '../utils/queryClient'
import { toast } from './useToast'
import type {
  ProductFormValues,
  ProductsQueryParams,
  ProductStatus,
  UpdateProductRequest,
} from '../types'

export const useProducts = (params: ProductsQueryParams) =>
  useQuery({
    queryKey: ['products', params],
    queryFn: () => productsApi.list(params),
    placeholderData: (previousData) => previousData,
  })

export const useCreateProduct = () =>
  useMutation({
    mutationFn: (payload: ProductFormValues) => productsApi.create(payload),
    onSuccess: () => {
      toast.success('Produit cree avec succes')
      queryClient.invalidateQueries({ queryKey: ['products'] })
      queryClient.invalidateQueries({ queryKey: ['categories'] })
      queryClient.invalidateQueries({ queryKey: ['dashboard'] })
    },
    onError: () => {
      toast.error('Creation du produit impossible')
    },
  })

export const useUpdateProduct = () =>
  useMutation({
    mutationFn: ({ id, payload }: { id: number; payload: UpdateProductRequest }) =>
      productsApi.update(id, payload),
    onSuccess: () => {
      toast.success('Produit mis a jour avec succes')
      queryClient.invalidateQueries({ queryKey: ['products'] })
      queryClient.invalidateQueries({ queryKey: ['categories'] })
      queryClient.invalidateQueries({ queryKey: ['dashboard'] })
    },
    onError: () => {
      toast.error('Mise a jour du produit impossible')
    },
  })

export const useUpdateProductStatus = () =>
  useMutation({
    mutationFn: ({ id, status }: { id: number; status: ProductStatus }) =>
      productsApi.updateStatus(id, status),
    onSuccess: () => {
      toast.success('Statut du produit mis a jour')
      queryClient.invalidateQueries({ queryKey: ['products'] })
      queryClient.invalidateQueries({ queryKey: ['categories'] })
      queryClient.invalidateQueries({ queryKey: ['dashboard'] })
    },
    onError: () => {
      toast.error('Impossible de changer le statut du produit')
    },
  })

export const useDeleteProduct = () =>
  useMutation({
    mutationFn: (id: number) => productsApi.delete(id),
    onSuccess: () => {
      toast.success('Produit supprime avec succes')
      queryClient.invalidateQueries({ queryKey: ['products'] })
      queryClient.invalidateQueries({ queryKey: ['categories'] })
      queryClient.invalidateQueries({ queryKey: ['dashboard'] })
    },
    onError: () => {
      toast.error('Suppression du produit impossible')
    },
  })
