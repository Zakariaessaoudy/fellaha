import type { LucideIcon } from 'lucide-react'
import {
  AlertCircle,
  Grid,
  LayoutDashboard,
  Package,
  ScrollText,
  ShoppingCart,
  Users,
} from 'lucide-react'

export interface AdminRouteMeta {
  label: string
  path: string
  icon: LucideIcon
  breadcrumb: string[]
}

export const adminRoutes: AdminRouteMeta[] = [
  {
    label: 'Tableau de bord',
    path: '/dashboard',
    icon: LayoutDashboard,
    breadcrumb: ['Administration', 'Tableau de bord'],
  },
  {
    label: 'Utilisateurs',
    path: '/users',
    icon: Users,
    breadcrumb: ['Administration', 'Utilisateurs'],
  },
  {
    label: 'Produits',
    path: '/products',
    icon: Package,
    breadcrumb: ['Administration', 'Produits'],
  },
  {
    label: 'Commandes',
    path: '/orders',
    icon: ShoppingCart,
    breadcrumb: ['Administration', 'Commandes'],
  },
  {
    label: 'Categories',
    path: '/categories',
    icon: Grid,
    breadcrumb: ['Administration', 'Categories'],
  },
  {
    label: 'Signalements',
    path: '/reports',
    icon: AlertCircle,
    breadcrumb: ['Administration', 'Signalements'],
  },
  {
    label: 'Journal',
    path: '/journal',
    icon: ScrollText,
    breadcrumb: ['Administration', 'Journal'],
  },
]
