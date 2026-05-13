import { useMutation, useQuery } from '@tanstack/react-query'
import { reportsApi } from '../api/reports.api'
import { queryClient } from '../utils/queryClient'
import { toast } from './useToast'
import type { ReportsQueryParams, ReportStatus } from '../types'

export const useReports = (params: ReportsQueryParams) =>
  useQuery({
    queryKey: ['reports', params],
    queryFn: () => reportsApi.list(params),
    placeholderData: (previousData) => previousData,
  })

export const useUpdateReportStatus = () =>
  useMutation({
    mutationFn: ({ id, status, adminNote }: { id: number; status: ReportStatus; adminNote?: string }) =>
      reportsApi.updateStatus(id, status, adminNote),
    onSuccess: () => {
      toast.success('Signalement mis a jour')
      queryClient.invalidateQueries({ queryKey: ['reports'] })
      queryClient.invalidateQueries({ queryKey: ['dashboard'] })
    },
    onError: () => {
      toast.error('Mise a jour du signalement impossible')
    },
  })
