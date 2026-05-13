import { axiosInstance } from './axiosInstance'
import type {
  OrderDetail,
  OrderStats,
  OrderStatus,
  OrdersQueryParams,
  PaginatedResponse,
  TimestampedMutationResponse,
  UpdateOrderStatusRequest,
  OrderItem,
} from '../types'

export const ordersApi = {
  list: (params: OrdersQueryParams) =>
    axiosInstance
      .get<PaginatedResponse<OrderItem>>('/api/admin/orders', { params })
      .then((response) => response.data),
  getById: (id: string) =>
    axiosInstance.get<OrderDetail>(`/api/admin/orders/${id}`).then((response) => response.data),
  updateStatus: (id: string, status: OrderStatus, reason?: string) =>
    axiosInstance
      .patch<TimestampedMutationResponse>(`/api/admin/orders/${id}/status`, {
        status,
        reason,
      } satisfies UpdateOrderStatusRequest)
      .then((response) => response.data),
  getStats: () => axiosInstance.get<OrderStats>('/api/admin/orders/stats').then((response) => response.data),
}
