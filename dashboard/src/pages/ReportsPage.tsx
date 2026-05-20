import { Eye } from 'lucide-react'
import { useState } from 'react'
import { DataTable } from '../components/ui/DataTable'
import { Modal } from '../components/ui/Modal'
import { Pagination } from '../components/ui/Pagination'
import { StatusBadge } from '../components/ui/StatusBadge'
import { useReports, useUpdateReportStatus } from '../hooks/useReports'
import { formatDateTime } from '../utils/formatters'
import type { Report, ReportStatus, ReportType } from '../types'

export const ReportsPage = () => {
  const [page, setPage] = useState(1)
  const [status, setStatus] = useState<ReportStatus | ''>('')
  const [type, setType] = useState<ReportType | ''>('')
  const [selectedReport, setSelectedReport] = useState<Report | null>(null)

  const { data, isLoading } = useReports({ page, size: 10, status, type })
  const updateStatus = useUpdateReportStatus()

  return (
    <div className="space-y-5">
      <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
        <select
          value={status}
          onChange={(event) => setStatus(event.target.value as ReportStatus | '')}
          className="h-11 rounded-xl border border-border bg-white px-4 text-sm text-ink outline-none"
        >
          <option value="">Tous les statuts</option>
          <option value="OPEN">Ouvert</option>
          <option value="IN_REVIEW">En revue</option>
          <option value="RESOLVED">Resolue</option>
        </select>
        <select
          value={type}
          onChange={(event) => setType(event.target.value as ReportType | '')}
          className="h-11 rounded-xl border border-border bg-white px-4 text-sm text-ink outline-none"
        >
          <option value="">Tous les types</option>
          <option value="PRODUCT">Produit</option>
          <option value="USER">Utilisateur</option>
          <option value="ORDER">Commande</option>
        </select>
      </div>

      <DataTable
        loading={isLoading}
        data={data?.items ?? []}
        columns={[
          { key: 'type', label: 'Type' },
          { key: 'targetName', label: 'Cible' },
          {
            key: 'reportedBy',
            label: 'Signale par',
            render: (value) => (value as { name: string }).name,
          },
          { key: 'reason', label: 'Raison' },
          {
            key: 'status',
            label: 'Statut',
            render: (value) => <StatusBadge status={value as ReportStatus} />,
          },
          {
            key: 'createdAt',
            label: 'Date',
            render: (value) => formatDateTime(String(value)),
          },
          {
            key: 'id',
            label: 'Actions',
            render: (_, row) => (
              <div className="flex items-center gap-3">
                <button
                  type="button"
                  className="rounded-lg p-2 hover:bg-surface-muted"
                  onClick={() => setSelectedReport(row)}
                >
                  <Eye className="h-4 w-4 text-primary" />
                </button>
                <select
                  value={row.status}
                  onChange={(event) =>
                    updateStatus.mutate({
                      id: row.id,
                      status: event.target.value as ReportStatus,
                      adminNote: 'Mise a jour depuis le tableau de bord',
                    })
                  }
                  className="h-9 rounded-lg border border-border px-3 text-xs outline-none"
                >
                  <option value="OPEN">OPEN</option>
                  <option value="IN_REVIEW">IN_REVIEW</option>
                  <option value="RESOLVED">RESOLVED</option>
                </select>
              </div>
            ),
          },
        ]}
      />

      <Pagination page={page} totalPages={data?.totalPages ?? 1} onPageChange={setPage} />

      <Modal
        open={selectedReport !== null}
        title="Detail signalement"
        onClose={() => setSelectedReport(null)}
      >
        {selectedReport ? (
          <div className="space-y-4">
            <div className="rounded-2xl bg-surface-muted p-4">
              <p className="text-sm text-ink-muted">Cible</p>
              <p className="mt-1 font-semibold text-ink">{selectedReport.targetName}</p>
            </div>
            <div className="rounded-2xl bg-surface-muted p-4">
              <p className="text-sm text-ink-muted">Raison</p>
              <p className="mt-1 font-semibold text-ink">{selectedReport.reason}</p>
            </div>
            <div className="rounded-2xl bg-surface-muted p-4">
              <p className="text-sm text-ink-muted">Signale par</p>
              <p className="mt-1 font-semibold text-ink">{selectedReport.reportedBy.name}</p>
            </div>
          </div>
        ) : null}
      </Modal>
    </div>
  )
}
