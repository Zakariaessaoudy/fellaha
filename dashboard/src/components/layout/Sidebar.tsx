import { NavLink } from 'react-router-dom'
import { adminRoutes } from '../../router/routeMeta'
import { useAuthStore } from '../../store/authStore'

export const Sidebar = () => {
  const user = useAuthStore((state) => state.user)

  return (
    <aside className="fixed left-0 top-0 flex h-screen w-[260px] flex-col bg-primary">
      <div className="px-6 py-5 text-xl font-bold text-white">FELLah Admin</div>

      <nav className="mt-2 flex-1 space-y-2 px-2">
        {adminRoutes.map((route) => {
          const Icon = route.icon

          return (
            <NavLink
              key={route.path}
              to={route.path}
              className={({ isActive }) =>
                `mx-2 flex items-center gap-3 rounded-xl px-4 py-3 transition ${
                  isActive ? 'bg-white font-semibold text-primary' : 'text-white/80 hover:bg-white/10'
                }`
              }
            >
              <Icon className="h-5 w-5" />
              <span>{route.label}</span>
            </NavLink>
          )
        })}
      </nav>

      <div className="flex items-center gap-3 border-t border-white/10 p-4">
        <img
          src={user?.avatarUrl ?? 'https://i.pravatar.cc/80?img=12'}
          alt={user?.fullName ?? 'Admin'}
          className="h-11 w-11 rounded-full object-cover"
        />
        <div>
          <p className="text-sm font-medium text-white">{user?.fullName ?? 'Admin FELLah'}</p>
          <p className="text-xs text-white/60">{user?.jobTitle ?? 'Gestion du Terroir'}</p>
        </div>
      </div>
    </aside>
  )
}
