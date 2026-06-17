import { axiosInstance } from './axiosInstance'
import type {
  MessageResponse,
  PaginatedResponse,
  ProductFormValues,
  ProductItem,
  ProductMutationResponse,
  ProductsQueryParams,
  ProductStatus,
  UpdateProductRequest,
  UpdateProductStatusRequest,
} from '../types'

export const productsApi = {
  list: (params: ProductsQueryParams) =>
    axiosInstance
      .get<PaginatedResponse<ProductItem>>('/api/admin/products', { params })
      .then((response) => response.data),
  create: (payload: ProductFormValues) =>
    axiosInstance
      .post<ProductMutationResponse>('/api/admin/products', {
        ...payload,
        farmerId: payload.farmerId || undefined,
      })
      .then((response) => response.data),
  update: (id: number, payload: UpdateProductRequest) =>
    axiosInstance.put<ProductMutationResponse>(`/api/admin/products/${id}`, payload).then((response) => response.data),
  updateStatus: (id: number, status: ProductStatus) =>
    axiosInstance
      .patch<ProductMutationResponse>(`/api/admin/products/${id}/status`, {
        status,
      } satisfies UpdateProductStatusRequest)
      .then((response) => response.data),
  delete: (id: number) =>
    axiosInstance.delete<MessageResponse>(`/api/admin/products/${id}`).then((response) => response.data),
}
