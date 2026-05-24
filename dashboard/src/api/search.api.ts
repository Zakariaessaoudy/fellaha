import { axiosInstance } from './axiosInstance'
import type { SearchQueryParams, SearchResults } from '../types'

export const searchApi = {
  search: (params: SearchQueryParams) =>
    axiosInstance.get<SearchResults>('/api/admin/search', { params }).then((response) => response.data),
}
