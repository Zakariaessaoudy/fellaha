import { AlertCircle, Bell, ShoppingCart, User } from 'lucide-react'
import { useState } from 'react'
import { useNotifications } from '../../hooks/useNotifications'
import { relativeTimeFromNow } from '../../utils/formatters'
import { LoadingSkeleton } from './LoadingSkeleton'

const iconByType = {
  ORDER: ShoppingCart,
  REPORT: AlertCircle,
  USER: User,
}

export const NotificationDropdown = () => {
  const [open, setOpen] = useState(false)
  const { data, isLoading } = useNotifications()

  return (
    <div className="relative">
      <button
        type="button"
        onClick={() => setOpen((value) => !value)}
        className="relative rounded-full p-2 text-ink transition hover:bg-surface-muted"
      >
        <Bell className="h-5 w-5" />
        {data && data.unreadCount > 0 ? (
          <span className="absolute right-1 top-1 inline-flex h-4 min-w-4 items-center justify-center rounded-full bg-red-500 px-1 text-[10px] font-semibold text-white">
            {data.unreadCount}
          </span>
        ) : null}
      </button>

      {open ? (
        <div className="absolute right-0 top-12 z-30 w-96 rounded-2xl border border-border bg-white p-3 shadow-xl">
          <div className="mb-3 flex items-center justify-between px-2">
            <h3 className="text-sm font-semibold text-ink">Notifications</h3>
            {data ? <span className="text-xs text-ink-muted">{data.unreadCount} non lues</span> : null}
          </div>
          <div className="max-h-96 space-y-2 overflow-y-auto">
            {isLoading
              ? Array.from({ length: 3 }, (_, index) => (
                  <LoadingSkeleton key={index} className="h-20 w-full rounded-2xl" />
                ))
              : data?.items.map((item) => {
                  const Icon = iconByType[item.type]

                  return (
                    <div
                      key={item.id}
                      className={`rounded-2xl border border-border p-3 ${
                        !item.read ? 'border-l-4 border-l-primary-accent bg-primary-bg/40' : ''
                      }`}
                    >
                      <div className="flex gap-3">
                        <div className="mt-1 rounded-xl bg-primary-bg p-2 text-primary">
                          <Icon className="h-4 w-4" />
                        </div>
                        <div className="min-w-0 flex-1">
                          <div className="flex items-center justify-between gap-3">
                            <p className="text-sm font-semibold text-ink">{item.title}</p>
                            <span className="text-xs text-ink-muted">
                              {relativeTimeFromNow(item.createdAt)}
                            </span>
                          </div>
                          <p className="mt-1 text-sm text-ink-muted">{item.message}</p>
                        </div>
                      </div>
                    </div>
                  )
                })}
          </div>
        </div>
      ) : null}
    </div>
  )
}
