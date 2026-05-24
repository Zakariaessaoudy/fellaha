import { axiosInstance } from './axiosInstance'
import type {
  ChartSeries,
  DashboardOverview,
  DashboardRecentOrdersResponse,
  NotificationsResponse,
} from '../types'

export const dashboardApi = {
  getOverview: () =>
    axiosInstance.get<DashboardOverview>('/api/admin/dashboard/overview').then((response) => response.data),
  getOrdersByDay: (range = '7d') =>
    axiosInstance
      .get<ChartSeries>('/api/admin/dashboard/orders-by-day', { params: { range } })
      .then((response) => response.data),
  getRegistrationsByWeek: (range = '30d') =>
    axiosInstance
      .get<ChartSeries>('/api/admin/dashboard/registrations-by-week', { params: { range } })
      .then((response) => response.data),
  getRecentOrders: (limit = 10) =>
    axiosInstance
      .get<DashboardRecentOrdersResponse>('/api/admin/dashboard/recent-orders', { params: { limit } })
      .then((response) => response.data),
  getNotifications: () =>
    axiosInstance
      .get<NotificationsResponse>('/api/admin/dashboard/notifications')
      .then((response) => response.data),
}
