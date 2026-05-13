import { useMutation, useQuery } from '@tanstack/react-query'
import { ordersApi } from '../api/orders.api'
import { queryClient } from '../utils/queryClient'
import { toast } from './useToast'
import type { OrderStatus, OrdersQueryParams } from '../types'

export const useOrders = (params: OrdersQueryParams) =>
  useQuery({
    queryKey: ['orders', params],
    queryFn: () => ordersApi.list(params),
    placeholderData: (previousData) => previousData,
  })

export const useOrderDetail = (id: string | null) =>
  useQuery({
    queryKey: ['orders', 'detail', id],
    queryFn: () => ordersApi.getById(id as string),
    enabled: id !== null,
  })

export const useOrderStats = () =>
  useQuery({
    queryKey: ['orders', 'stats'],
    queryFn: ordersApi.getStats,
    staleTime: 60_000,
  })

export const useUpdateOrderStatus = () =>
  useMutation({
    mutationFn: ({ id, status, reason }: { id: string; status: OrderStatus; reason?: string }) =>
      ordersApi.updateStatus(id, status, reason),
    onSuccess: () => {
      toast.success('Statut de commande mis a jour')
      queryClient.invalidateQueries({ queryKey: ['orders'] })
      queryClient.invalidateQueries({ queryKey: ['dashboard'] })
    },
    onError: () => {
      toast.error('Mise a jour du statut de commande impossible')
    },
  })
