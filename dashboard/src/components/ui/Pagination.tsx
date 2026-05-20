interface PaginationProps {
  page: number
  totalPages: number
  onPageChange: (page: number) => void
}

export const Pagination = ({ page, totalPages, onPageChange }: PaginationProps) => (
  <div className="mt-4 flex items-center justify-between">
    <p className="text-sm text-ink-muted">
      Page <span className="font-semibold text-ink">{page}</span> sur{' '}
      <span className="font-semibold text-ink">{Math.max(totalPages, 1)}</span>
    </p>
    <div className="flex items-center gap-2">
      <button
        type="button"
        className="rounded-xl border border-border px-4 py-2 text-sm font-medium text-ink disabled:cursor-not-allowed disabled:opacity-50"
        onClick={() => onPageChange(page - 1)}
        disabled={page <= 1}
      >
        Precedent
      </button>
      <button
        type="button"
        className="rounded-xl border border-border px-4 py-2 text-sm font-medium text-ink disabled:cursor-not-allowed disabled:opacity-50"
        onClick={() => onPageChange(page + 1)}
        disabled={page >= totalPages}
      >
        Suivant
      </button>
    </div>
  </div>
)
