import { axiosInstance } from './axiosInstance'
import type {
  AuthUser,
  LoginRequest,
  LoginResponse,
  RefreshTokenRequest,
  RefreshTokenResponse,
} from '../types'

export const authApi = {
  login: (payload: LoginRequest) =>
    axiosInstance.post<LoginResponse>('/api/auth/login', payload).then((response) => response.data),
  refresh: (payload: RefreshTokenRequest) =>
    axiosInstance
      .post<RefreshTokenResponse>('/api/auth/refresh', payload)
      .then((response) => response.data),
  me: () => axiosInstance.get<AuthUser>('/api/auth/me').then((response) => response.data),
}
