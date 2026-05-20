import { useQuery } from '@tanstack/react-query'
import { dashboardApi } from '../api/dashboard.api'

export const useDashboardOverview = () =>
  useQuery({
    queryKey: ['dashboard', 'overview'],
    queryFn: dashboardApi.getOverview,
    staleTime: 60_000,
  })

export const useOrdersByDay = (range = '7d') =>
  useQuery({
    queryKey: ['dashboard', 'orders-by-day', range],
    queryFn: () => dashboardApi.getOrdersByDay(range),
    staleTime: 60_000,
  })

export const useRegistrationsByWeek = (range = '30d') =>
  useQuery({
    queryKey: ['dashboard', 'registrations-by-week', range],
    queryFn: () => dashboardApi.getRegistrationsByWeek(range),
    staleTime: 60_000,
  })

export const useRecentOrders = (limit = 10) =>
  useQuery({
    queryKey: ['dashboard', 'recent-orders', limit],
    queryFn: () => dashboardApi.getRecentOrders(limit),
    staleTime: 60_000,
  })
