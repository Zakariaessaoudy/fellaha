import { axiosInstance } from './axiosInstance'
import type {
  CategoryFormValues,
  CategoryListResponse,
  CategoryMutationResponse,
  MessageResponse,
} from '../types'

export const categoriesApi = {
  list: () => axiosInstance.get<CategoryListResponse>('/api/admin/categories').then((response) => response.data),
  create: (payload: CategoryFormValues) =>
    axiosInstance
      .post<CategoryMutationResponse>('/api/admin/categories', payload)
      .then((response) => response.data),
  update: (id: number, payload: CategoryFormValues) =>
    axiosInstance
      .put<CategoryMutationResponse>(`/api/admin/categories/${id}`, payload)
      .then((response) => response.data),
  delete: (id: number) =>
    axiosInstance.delete<MessageResponse>(`/api/admin/categories/${id}`).then((response) => response.data),
}
