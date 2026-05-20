import { Package, ShoppingCart, Star, Users } from 'lucide-react'
import { Link } from 'react-router-dom'
import { OrdersByDayChart } from '../components/charts/OrdersByDayChart'
import { RegistrationsByWeekChart } from '../components/charts/RegistrationsByWeekChart'
import { DataTable } from '../components/ui/DataTable'
import { LoadingSkeleton } from '../components/ui/LoadingSkeleton'
import { StatCard } from '../components/ui/StatCard'
import { StatusBadge } from '../components/ui/StatusBadge'
import { useDashboardOverview, useRecentOrders } from '../hooks/useDashboard'
import { formatCurrency } from '../utils/formatters'
import type { OrderStatus } from '../types'

export const DashboardPage = () => {
  const { data: overview, isLoading: loadingOverview } = useDashboardOverview()
  const { data: recentOrders, isLoading: loadingOrders } = useRecentOrders(10)

  return (
    <div>
      <div className="grid grid-cols-1 gap-4 xl:grid-cols-4">
        {loadingOverview || !overview
          ? Array.from({ length: 4 }, (_, index) => (
              <LoadingSkeleton key={index} className="h-48 w-full rounded-2xl" />
            ))
          : (
              <>
                <StatCard
                  title="Utilisateurs inscrits"
                  value={overview.cards.registeredUsers.value.toLocaleString('fr-MA')}
                  icon={<Users className="h-6 w-6" />}
                  badge={{
                    text: `${overview.cards.registeredUsers.changePercent ?? 0}%`,
                    direction: overview.cards.registeredUsers.changeDirection ?? 'UP',
                  }}
                />
                <StatCard
                  title="Commandes aujourd'hui"
                  value={overview.cards.ordersToday.value}
                  icon={<ShoppingCart className="h-6 w-6" />}
                  sub={overview.cards.ordersToday.label}
                />
                <StatCard
                  title="Produits actifs"
                  value={overview.cards.activeProducts.value}
                  icon={<Package className="h-6 w-6" />}
                />
                <StatCard
                  title="Note moyenne"
                  value={overview.cards.averageRating.value}
                  icon={<Star className="h-6 w-6" />}
                  sub={`/ ${overview.cards.averageRating.scale ?? 5}`}
                />
              </>
            )}
      </div>

      <div className="mt-6 grid grid-cols-1 gap-4 xl:grid-cols-2">
        <div className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
          <div className="mb-6 flex items-center justify-between">
            <h2 className="text-2xl font-semibold text-ink">Commandes par jour</h2>
            <span className="text-sm text-ink-muted">Volume</span>
          </div>
          <OrdersByDayChart />
        </div>

        <div className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
          <div className="mb-6 flex items-center justify-between">
            <h2 className="text-2xl font-semibold text-ink">Inscriptions par semaine</h2>
          </div>
          <RegistrationsByWeekChart />
        </div>
      </div>

      <div className="mt-6 rounded-2xl bg-white shadow-sm ring-1 ring-black/5">
        <div className="flex items-center justify-between rounded-t-2xl bg-primary px-6 py-5">
          <h2 className="text-2xl font-semibold text-white">Dernieres commandes</h2>
          <Link to="/orders" className="text-sm font-medium text-white/90 transition hover:text-white">
            Voir tout →
          </Link>
        </div>
        <div className="p-6">
          <DataTable
            loading={loadingOrders}
            data={recentOrders?.items ?? []}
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
                render: (value, row) => (
                  <span className="font-semibold">
                    {formatCurrency(value as number, String(row.currency))}
                  </span>
                ),
              },
              {
                key: 'status',
                label: 'Statut',
                render: (value) => <StatusBadge status={value as OrderStatus} />,
              },
            ]}
          />
        </div>
      </div>
    </div>
  )
}
