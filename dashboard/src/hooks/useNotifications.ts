import { useQuery } from '@tanstack/react-query'
import { dashboardApi } from '../api/dashboard.api'

export const useNotifications = () =>
  useQuery({
    queryKey: ['dashboard', 'notifications'],
    queryFn: dashboardApi.getNotifications,
    refetchInterval: 60_000,
    staleTime: 30_000,
  })
