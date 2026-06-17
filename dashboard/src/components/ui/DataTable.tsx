import type { ReactNode } from 'react'
import { LoadingSkeleton } from './LoadingSkeleton'

type ColumnDef<T extends object> = {
  key: keyof T
  label: string
  render?: (value: T[keyof T], row: T) => ReactNode
}

interface DataTableProps<T extends object> {
  columns: ColumnDef<T>[]
  data: T[]
  loading?: boolean
  emptyMessage?: string
}

export const DataTable = <T extends object>({
  columns,
  data,
  loading = false,
  emptyMessage = 'Aucune donnee disponible.',
}: DataTableProps<T>) => (
  <div className="overflow-hidden rounded-2xl border border-border bg-white">
    <div className="overflow-x-auto">
      <table className="min-w-full divide-y divide-border">
        <thead className="bg-surface-muted">
          <tr>
            {columns.map((column, columnIndex) => (
              <th
                key={`${String(column.key)}-${columnIndex}`}
                className="px-5 py-4 text-left text-xs font-semibold uppercase tracking-[0.18em] text-ink-muted"
              >
                {column.label}
              </th>
            ))}
          </tr>
        </thead>
        <tbody className="divide-y divide-border">
          {loading
            ? Array.from({ length: 5 }, (_, rowIndex) => (
                <tr key={`skeleton-${rowIndex}`} className="bg-white">
                  {columns.map((column, columnIndex) => (
                    <td key={`${String(column.key)}-${columnIndex}-${rowIndex}`} className="px-5 py-4">
                      <LoadingSkeleton className="h-5 w-full" />
                    </td>
                  ))}
                </tr>
              ))
            : null}
          {!loading && data.length === 0 ? (
            <tr>
              <td className="px-5 py-10 text-center text-sm text-ink-muted" colSpan={columns.length}>
                {emptyMessage}
              </td>
            </tr>
          ) : null}
          {!loading
            ? data.map((row, rowIndex) => (
                <tr key={rowIndex} className="border-b border-border transition hover:bg-surface-muted/50">
                  {columns.map((column, columnIndex) => (
                    <td key={`${String(column.key)}-${columnIndex}`} className="px-5 py-4 text-sm text-ink">
                      {column.render ? column.render(row[column.key], row) : String(row[column.key] ?? '')}
                    </td>
                  ))}
                </tr>
              ))
            : null}
        </tbody>
      </table>
    </div>
  </div>
)
