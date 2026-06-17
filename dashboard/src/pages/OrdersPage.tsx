import { CheckCircle2, Eye, Truck, XCircle } from 'lucide-react'
import { useState } from 'react'
import { DataTable } from '../components/ui/DataTable'
import { Modal } from '../components/ui/Modal'
import { Pagination } from '../components/ui/Pagination'
import { StatusBadge } from '../components/ui/StatusBadge'
import { useOrderDetail, useOrders, useUpdateOrderStatus } from '../hooks/useOrders'
import { formatCurrency, formatDateTime } from '../utils/formatters'
import type { OrderStatus } from '../types'

export const OrdersPage = () => {
  const [page, setPage] = useState(1)
  const [status, setStatus] = useState<OrderStatus | ''>('')
  const [dateFrom, setDateFrom] = useState('')
  const [dateTo, setDateTo] = useState('')
  const [selectedOrderId, setSelectedOrderId] = useState<string | null>(null)

  const { data, isLoading } = useOrders({ page, size: 10, status, dateFrom, dateTo })
  const { data: orderDetail } = useOrderDetail(selectedOrderId)
  const updateStatus = useUpdateOrderStatus()

  return (
    <div className="space-y-5">
      <div className="grid grid-cols-1 gap-4 lg:grid-cols-3">
        <select
          value={status}
          onChange={(event) => {
            setPage(1)
            setStatus(event.target.value as OrderStatus | '')
          }}
          className="h-11 rounded-xl border border-border bg-white px-4 text-sm text-ink outline-none"
        >
          <option value="">Tous les statuts</option>
          <option value="PENDING">En attente</option>
          <option value="CONFIRMED">Confirmee</option>
          <option value="DELIVERED">Livree</option>
          <option value="CANCELLED">Annulee</option>
        </select>
        <input
          type="date"
          value={dateFrom}
          onChange={(event) => {
            setPage(1)
            setDateFrom(event.target.value)
          }}
          className="h-11 rounded-xl border border-border bg-white px-4 text-sm text-ink outline-none"
        />
        <input
          type="date"
          value={dateTo}
          onChange={(event) => {
            setPage(1)
            setDateTo(event.target.value)
          }}
          className="h-11 rounded-xl border border-border bg-white px-4 text-sm text-ink outline-none"
        />
      </div>

      <DataTable
        loading={isLoading}
        data={data?.items ?? []}
        columns={[
          {
            key: 'id',
            label: 'N° commande',
            render: (value) => <span className="font-semibold">{String(value)}</span>,
          },
          {
            key: 'client',
            label: 'Client',
            render: (value) => (value as { name: string }).name,
          },
          {
            key: 'farmer',
            label: 'Agriculteur',
            render: (value) => (value as { name: string }).name,
          },
          {
            key: 'amount',
            label: 'Montant',
            render: (value, row) => formatCurrency(value as number, row.currency),
          },
          {
            key: 'status',
            label: 'Statut',
            render: (value) => <StatusBadge status={value as OrderStatus} />,
          },
          {
            key: 'createdAt',
            label: 'Date',
            render: (value) => formatDateTime(String(value)),
          },
          {
            key: 'id',
            label: 'Actions',
            render: (value, row) => (
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  title="Voir"
                  className="rounded-lg p-2 hover:bg-surface-muted"
                  onClick={() => setSelectedOrderId(String(value))}
                >
                  <Eye className="h-4 w-4 text-primary" />
                </button>
                <button
                  type="button"
                  title="Confirmer"
                  disabled={row.status !== 'PENDING'}
                  className="rounded-lg p-2 hover:bg-surface-muted disabled:cursor-not-allowed disabled:opacity-30"
                  onClick={() =>
                    updateStatus.mutate({
                      id: String(value),
                      status: 'CONFIRMED',
                    })
                  }
                >
                  <CheckCircle2 className="h-4 w-4 text-blue-600" />
                </button>
                <button
                  type="button"
                  title="Livrer"
                  disabled={row.status !== 'CONFIRMED'}
                  className="rounded-lg p-2 hover:bg-surface-muted disabled:cursor-not-allowed disabled:opacity-30"
                  onClick={() =>
                    updateStatus.mutate({
                      id: String(value),
                      status: 'DELIVERED',
                    })
                  }
                >
                  <Truck className="h-4 w-4 text-gray-700" />
                </button>
                <button
                  type="button"
                  title="Annuler"
                  disabled={row.status === 'DELIVERED' || row.status === 'CANCELLED'}
                  className="rounded-lg p-2 hover:bg-surface-muted disabled:cursor-not-allowed disabled:opacity-30"
                  onClick={() =>
                    updateStatus.mutate({
                      id: String(value),
                      status: 'CANCELLED',
                      reason: 'Annulation admin',
                    })
                  }
                >
                  <XCircle className="h-4 w-4 text-red-500" />
                </button>
              </div>
            ),
          },
        ]}
      />

      <Pagination page={page} totalPages={data?.totalPages ?? 1} onPageChange={setPage} />

      <Modal
        open={selectedOrderId !== null}
        title="Detail commande"
        onClose={() => setSelectedOrderId(null)}
      >
        {orderDetail ? (
          <div className="space-y-5">
            <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
              <div className="rounded-2xl bg-surface-muted p-4">
                <p className="text-sm text-ink-muted">Client</p>
                <p className="mt-1 font-semibold text-ink">{orderDetail.client.name}</p>
              </div>
              <div className="rounded-2xl bg-surface-muted p-4">
                <p className="text-sm text-ink-muted">Agriculteur</p>
                <p className="mt-1 font-semibold text-ink">{orderDetail.farmer.name}</p>
              </div>
            </div>

            <div className="rounded-2xl border border-border">
              <table className="min-w-full text-sm">
                <thead className="bg-surface-muted text-left text-ink-muted">
                  <tr>
                    <th className="px-4 py-3">Produit</th>
                    <th className="px-4 py-3">Qte</th>
                    <th className="px-4 py-3">Prix</th>
                    <th className="px-4 py-3">Total</th>
                  </tr>
                </thead>
                <tbody>
                  {orderDetail.items.map((item) => (
                    <tr key={item.productId} className="border-t border-border">
                      <td className="px-4 py-3">{item.name}</td>
                      <td className="px-4 py-3">{item.qty}</td>
                      <td className="px-4 py-3">{formatCurrency(item.unitPrice)}</td>
                      <td className="px-4 py-3">{formatCurrency(item.total)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            <div>
              <p className="mb-3 text-sm font-semibold text-ink">Timeline</p>
              <div className="space-y-3">
                {orderDetail.timeline.map((step) => (
                  <div
                    key={`${step.status}-${step.at}`}
                    className="flex items-center justify-between rounded-2xl bg-surface-muted px-4 py-3"
                  >
                    <StatusBadge status={step.status} />
                    <span className="text-sm text-ink-muted">{formatDateTime(step.at)}</span>
                  </div>
                ))}
              </div>
            </div>
          </div>
        ) : null}
      </Modal>
    </div>
  )
}
