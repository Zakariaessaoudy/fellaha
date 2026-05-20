import axios, {
  AxiosError,
  type AxiosResponse,
  type InternalAxiosRequestConfig,
} from 'axios'
import { authStore } from '../store/authStore'
import type { RefreshTokenResponse } from '../types'

interface RetryableAxiosRequestConfig extends InternalAxiosRequestConfig {
  _retry?: boolean
}

export const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || ''

const axiosInstance = axios.create({
  baseURL: API_BASE_URL,
})

axiosInstance.interceptors.request.use((config: InternalAxiosRequestConfig) => {
  const { accessToken } = authStore.getState()

  if (accessToken) {
    config.headers.set('Authorization', `Bearer ${accessToken}`)
  }

  return config
})

axiosInstance.interceptors.response.use(
  (response: AxiosResponse) => response,
  async (error: AxiosError) => {
    const originalRequest = error.config as RetryableAxiosRequestConfig | undefined

    if (error.response?.status !== 401 || !originalRequest || originalRequest._retry) {
      return Promise.reject(error)
    }

    const { refreshToken, setTokens, logout } = authStore.getState()

    if (!refreshToken) {
      logout()
      window.location.href = '/login'
      return Promise.reject(error)
    }

    originalRequest._retry = true

    try {
      const response = await axios.post<RefreshTokenResponse>(
        `${API_BASE_URL}/api/auth/refresh`,
        { refreshToken },
      )

      setTokens(response.data.accessToken, response.data.refreshToken ?? refreshToken)
      originalRequest.headers.set('Authorization', `Bearer ${response.data.accessToken}`)

      return await axiosInstance(originalRequest)
    } catch (refreshError) {
      logout()
      window.location.href = '/login'
      return Promise.reject(refreshError)
    }
  },
)

export { axiosInstance }
