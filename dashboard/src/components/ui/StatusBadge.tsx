import type { OrderStatus, ProductStatus, ReportStatus, UserStatus } from '../../types'

interface StatusBadgeProps {
  status: OrderStatus | UserStatus | ReportStatus | ProductStatus
}

const statusClassMap: Record<StatusBadgeProps['status'], string> = {
  DELIVERED: 'bg-gray-100 text-gray-700',
  ACTIVE: 'bg-gray-100 text-gray-700',
  RESOLVED: 'bg-gray-100 text-gray-700',
  PENDING: 'bg-orange-100 text-orange-700',
  OPEN: 'bg-orange-100 text-orange-700',
  IN_REVIEW: 'bg-orange-100 text-orange-700',
  CONFIRMED: 'bg-blue-100 text-blue-700',
  CANCELLED: 'bg-red-100 text-red-700',
  SUSPENDED: 'bg-red-100 text-red-700',
  INACTIVE: 'bg-gray-100 text-gray-700',
}

const labels: Record<StatusBadgeProps['status'], string> = {
  ACTIVE: 'Active',
  CANCELLED: 'Annulee',
  CONFIRMED: 'Confirmee',
  DELIVERED: 'Livree',
  IN_REVIEW: 'En revue',
  OPEN: 'Ouvert',
  PENDING: 'En attente',
  RESOLVED: 'Resolue',
  SUSPENDED: 'Suspendu',
  INACTIVE: 'Inactive',
}

export const StatusBadge = ({ status }: StatusBadgeProps) => (
  <span className={`inline-flex rounded-full px-3 py-1 text-xs font-medium ${statusClassMap[status]}`}>
    {labels[status]}
  </span>
)
