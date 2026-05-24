import { axiosInstance } from './axiosInstance'
import type {
  PaginatedResponse,
  Report,
  ReportsQueryParams,
  ReportStatus,
  TimestampedMutationResponse,
  UpdateReportStatusRequest,
} from '../types'

export const reportsApi = {
  list: (params: ReportsQueryParams) =>
    axiosInstance
      .get<PaginatedResponse<Report>>('/api/admin/reports', { params })
      .then((response) => response.data),
  updateStatus: (id: number, status: ReportStatus, adminNote?: string) =>
    axiosInstance
      .patch<TimestampedMutationResponse>(`/api/admin/reports/${id}/status`, {
        status,
        adminNote,
      } satisfies UpdateReportStatusRequest)
      .then((response) => response.data),
}
