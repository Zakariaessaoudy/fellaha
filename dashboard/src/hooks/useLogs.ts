import { useQuery } from '@tanstack/react-query'
import { logsApi } from '../api/logs.api'
import type { LogsQueryParams } from '../types'

export const useLogs = (params: LogsQueryParams) =>
  useQuery({
    queryKey: ['logs', params],
    queryFn: () => logsApi.list(params),
    placeholderData: (previousData) => previousData,
  })
