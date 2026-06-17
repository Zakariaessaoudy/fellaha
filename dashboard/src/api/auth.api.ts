import axios from 'axios'
import { API_BASE_URL, axiosInstance } from './axiosInstance'
import type {
  AuthUser,
  LoginApiResponse,
  LoginRequest,
  LoginResponse,
  LogoutResponse,
  RefreshTokenRequest,
  RefreshTokenResponse,
} from '../types'

export const authApi = {
  login: async (payload: LoginRequest): Promise<LoginResponse> => {
    const response = await axiosInstance.post<LoginApiResponse>('/api/auth/login', payload)

    let user: AuthUser = {
      ...response.data.user,
      jobTitle: 'Administration FELLah',
      permissions: [],
      avatarUrl: response.data.user.avatarUrl ?? '',
    }

    try {
      const me = await axios.get<AuthUser>(`${API_BASE_URL}/api/auth/me`, {
        headers: {
          Authorization: `Bearer ${response.data.accessToken}`,
        },
      })
      user = {
        ...me.data,
        avatarUrl: me.data.avatarUrl ?? '',
      }
    } catch {
      // Login already returned enough admin identity data; do not fail sign-in
      // just because the optional profile refresh is unavailable.
    }

    return {
      accessToken: response.data.accessToken,
      refreshToken: response.data.refreshToken,
      tokenType: response.data.tokenType,
      expiresIn: response.data.expiresIn,
      user,
    }
  },
  refresh: (payload: RefreshTokenRequest) =>
    axiosInstance
      .post<RefreshTokenResponse>('/api/auth/refresh', payload)
      .then((response) => response.data),
  me: () => axiosInstance.get<AuthUser>('/api/auth/me').then((response) => response.data),
  logout: () =>
    axiosInstance.post<LogoutResponse>('/api/auth/logout').then((response) => response.data),
}
