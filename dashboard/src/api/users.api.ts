import { axiosInstance } from './axiosInstance'
import type {
  MessageResponse,
  PaginatedResponse,
  TimestampedMutationResponse,
  UpdateUserStatusRequest,
  UserDetail,
  UserItem,
  UserStatus,
  UsersQueryParams,
} from '../types'

export const usersApi = {
  list: (params: UsersQueryParams) =>
    axiosInstance
      .get<PaginatedResponse<UserItem>>('/api/admin/users', { params })
      .then((response) => response.data),
  getById: (id: number) =>
    axiosInstance.get<UserDetail>(`/api/admin/users/${id}`).then((response) => response.data),
  updateStatus: (id: number, status: UserStatus, reason?: string) =>
    axiosInstance
      .patch<TimestampedMutationResponse>(`/api/admin/users/${id}/status`, {
        status,
        reason,
      } satisfies UpdateUserStatusRequest)
      .then((response) => response.data),
  delete: (id: number) =>
    axiosInstance.delete<MessageResponse>(`/api/admin/users/${id}`).then((response) => response.data),
}
