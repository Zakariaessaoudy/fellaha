import { axiosInstance } from './axiosInstance'
import type { LogEntry, LogsQueryParams, PaginatedResponse } from '../types'

export const logsApi = {
  list: (params: LogsQueryParams) =>
    axiosInstance
      .get<PaginatedResponse<LogEntry>>('/api/admin/logs', { params })
      .then((response) => response.data),
}
