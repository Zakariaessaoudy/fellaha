import { useState } from 'react'
import { DataTable } from '../components/ui/DataTable'
import { Pagination } from '../components/ui/Pagination'
import { SearchInput } from '../components/ui/SearchInput'
import { useLogs } from '../hooks/useLogs'
import { formatDateTime } from '../utils/formatters'

export const JournalPage = () => {
  const [page, setPage] = useState(1)
  const [action, setAction] = useState('')
  const [userId, setUserId] = useState('')
  const [dateFrom, setDateFrom] = useState('')
  const [dateTo, setDateTo] = useState('')

  const { data, isLoading } = useLogs({ page, size: 10, action, userId, dateFrom, dateTo })

  return (
    <div className="space-y-5">
      <div className="grid grid-cols-1 gap-4 xl:grid-cols-4">
        <SearchInput placeholder="Filtrer par action..." onDebouncedChange={setAction} />
        <input
          value={userId}
          onChange={(event) => setUserId(event.target.value)}
          placeholder="ID utilisateur"
          className="h-11 rounded-xl border border-border bg-white px-4 text-sm text-ink outline-none"
        />
        <input
          type="date"
          value={dateFrom}
          onChange={(event) => setDateFrom(event.target.value)}
          className="h-11 rounded-xl border border-border bg-white px-4 text-sm text-ink outline-none"
        />
        <input
          type="date"
          value={dateTo}
          onChange={(event) => setDateTo(event.target.value)}
          className="h-11 rounded-xl border border-border bg-white px-4 text-sm text-ink outline-none"
        />
      </div>

      <DataTable
        loading={isLoading}
        data={data?.items ?? []}
        columns={[
          { key: 'action', label: 'Action' },
          {
            key: 'performedBy',
            label: 'Effectue par',
            render: (value) => (value as { name: string }).name,
          },
          {
            key: 'targetType',
            label: 'Cible',
            render: (value, row) => `${String(value)} #${row.targetId}`,
          },
          { key: 'detail', label: 'Detail' },
          { key: 'ip', label: 'IP' },
          {
            key: 'createdAt',
            label: 'Date',
            render: (value) => formatDateTime(String(value)),
          },
        ]}
      />

      <Pagination page={page} totalPages={data?.totalPages ?? 1} onPageChange={setPage} />
    </div>
  )
}
