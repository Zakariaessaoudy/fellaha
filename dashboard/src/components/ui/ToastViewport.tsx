import { X } from 'lucide-react'
import { useToast } from '../../hooks/useToast'

export const ToastViewport = () => {
  const { items, toast } = useToast()

  return (
    <div className="pointer-events-none fixed right-4 top-4 z-50 flex w-full max-w-sm flex-col gap-3">
      {items.map((item) => (
        <div
          key={item.id}
          className={`pointer-events-auto rounded-2xl border p-4 shadow-lg ${
            item.variant === 'success'
              ? 'border-primary-accent/30 bg-white'
              : 'border-red-200 bg-white'
          }`}
        >
          <div className="flex items-start justify-between gap-3">
            <div>
              <p className="text-sm font-semibold text-ink">{item.title}</p>
              {item.message ? <p className="mt-1 text-sm text-ink-muted">{item.message}</p> : null}
            </div>
            <button
              type="button"
              className="rounded-full p-1 text-ink-muted transition hover:bg-surface-muted hover:text-ink"
              onClick={() => toast.dismiss(item.id)}
            >
              <X className="h-4 w-4" />
            </button>
          </div>
        </div>
      ))}
    </div>
  )
}
