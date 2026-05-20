import { useQuery } from '@tanstack/react-query'
import { searchApi } from '../api/search.api'

export const useGlobalSearch = (query: string) =>
  useQuery({
    queryKey: ['search', query],
    queryFn: () => searchApi.search({ q: query }),
    enabled: query.trim().length > 0,
    staleTime: 15_000,
  })
