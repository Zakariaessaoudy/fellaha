import { Outlet, useLocation } from 'react-router-dom'
import { adminRoutes } from '../../router/routeMeta'
import { Sidebar } from './Sidebar'
import { Topbar } from './Topbar'

export const AdminLayout = () => {
  const location = useLocation()
  const route = adminRoutes.find((item) => item.path === location.pathname) ?? adminRoutes[0]

  return (
    <div className="min-h-screen bg-surface-muted">
      <Sidebar />
      <div className="ml-[260px] min-h-screen">
        <Topbar segments={route.breadcrumb} />
        <main className="p-6">
          <Outlet />
        </main>
      </div>
    </div>
  )
}
