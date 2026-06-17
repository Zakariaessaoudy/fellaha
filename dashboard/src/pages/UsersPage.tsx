import { Eye, Trash2, UserCog } from 'lucide-react'
import { useState } from 'react'
import { DataTable } from '../components/ui/DataTable'
import { Modal } from '../components/ui/Modal'
import { Pagination } from '../components/ui/Pagination'
import { SearchInput } from '../components/ui/SearchInput'
import { StatusBadge } from '../components/ui/StatusBadge'
import { useDeleteUser, useUpdateUserStatus, useUserDetail, useUsers } from '../hooks/useUsers'
import { formatCurrency, formatDateTime } from '../utils/formatters'
import type { UserStatus } from '../types'

export const UsersPage = () => {
  const [page, setPage] = useState(1)
  const [search, setSearch] = useState('')
  const [status, setStatus] = useState<UserStatus | ''>('')
  const [selectedUserId, setSelectedUserId] = useState<number | null>(null)

  const { data, isLoading } = useUsers({ page, size: 10, search, status })
  const { data: selectedUser } = useUserDetail(selectedUserId)
  const updateStatus = useUpdateUserStatus()
  const deleteUser = useDeleteUser()

  return (
    <div className="space-y-5">
      <div className="grid grid-cols-1 gap-4 md:grid-cols-[minmax(0,1fr)_220px]">
        <SearchInput
          placeholder="Rechercher un utilisateur..."
          onDebouncedChange={(value) => {
            setPage(1)
            setSearch(value)
          }}
        />
        <select
          value={status}
          onChange={(event) => {
            setPage(1)
            setStatus(event.target.value as UserStatus | '')
          }}
          className="h-11 rounded-xl border border-border bg-white px-4 text-sm text-ink outline-none"
        >
          <option value="">Tous les statuts</option>
          <option value="ACTIVE">Active</option>
          <option value="SUSPENDED">Suspendu</option>
        </select>
      </div>

      <DataTable
        loading={isLoading}
        data={data?.items ?? []}
        columns={[
          { key: 'fullName', label: 'Nom' },
          { key: 'email', label: 'Email' },
          { key: 'phone', label: 'Telephone' },
          { key: 'role', label: 'Role' },
          {
            key: 'status',
            label: 'Statut',
            render: (value) => <StatusBadge status={value as UserStatus} />,
          },
          {
            key: 'createdAt',
            label: 'Date inscription',
            render: (value) => formatDateTime(String(value)),
          },
          {
            key: 'id',
            label: 'Actions',
            render: (_, row) => (
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  title="Voir"
                  className="rounded-lg p-2 hover:bg-surface-muted"
                  onClick={() => setSelectedUserId(row.id)}
                >
                  <Eye className="h-4 w-4 text-ink-muted" />
                </button>
                <button
                  type="button"
                  title={row.status === 'ACTIVE' ? 'Suspendre' : 'Activer'}
                  className="rounded-lg p-2 hover:bg-surface-muted"
                  onClick={() =>
                    updateStatus.mutate({
                      id: row.id,
                      status: row.status === 'ACTIVE' ? 'SUSPENDED' : 'ACTIVE',
                      reason: row.status === 'ACTIVE' ? 'Moderation admin' : undefined,
                    })
                  }
                >
                  <UserCog className="h-4 w-4 text-primary" />
                </button>
                <button
                  type="button"
                  title="Supprimer"
                  className="rounded-lg p-2 hover:bg-surface-muted"
                  onClick={() => {
                    if (window.confirm(`Supprimer ${row.fullName} ?`)) {
                      deleteUser.mutate(row.id)
                    }
                  }}
                >
                  <Trash2 className="h-4 w-4 text-red-500" />
                </button>
              </div>
            ),
          },
        ]}
      />

      <Pagination page={page} totalPages={data?.totalPages ?? 1} onPageChange={setPage} />

      <Modal
        open={selectedUserId !== null}
        title="Detail utilisateur"
        onClose={() => setSelectedUserId(null)}
      >
        {selectedUser ? (
          <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
            <div className="rounded-2xl bg-surface-muted p-4">
              <p className="text-sm text-ink-muted">Nom</p>
              <p className="mt-1 font-semibold text-ink">{selectedUser.fullName}</p>
            </div>
            <div className="rounded-2xl bg-surface-muted p-4">
              <p className="text-sm text-ink-muted">Email</p>
              <p className="mt-1 font-semibold text-ink">{selectedUser.email}</p>
            </div>
            <div className="rounded-2xl bg-surface-muted p-4">
              <p className="text-sm text-ink-muted">Adresse</p>
              <p className="mt-1 font-semibold text-ink">{selectedUser.address}</p>
            </div>
            <div className="rounded-2xl bg-surface-muted p-4">
              <p className="text-sm text-ink-muted">Statut</p>
              <div className="mt-2">
                <StatusBadge status={selectedUser.status} />
              </div>
            </div>
            <div className="rounded-2xl bg-surface-muted p-4">
              <p className="text-sm text-ink-muted">Total commandes</p>
              <p className="mt-1 font-semibold text-ink">{selectedUser.totalOrders}</p>
            </div>
            <div className="rounded-2xl bg-surface-muted p-4">
              <p className="text-sm text-ink-muted">Total depense</p>
              <p className="mt-1 font-semibold text-ink">
                {formatCurrency(selectedUser.totalSpent)}
              </p>
            </div>
          </div>
        ) : null}
      </Modal>
    </div>
  )
}
