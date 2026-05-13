import type { ReactNode } from 'react'

interface StatCardProps {
  title: string
  value: string | number
  icon: ReactNode
  badge?: {
    text: string
    direction: 'UP' | 'DOWN'
  }
  sub?: string
}

export const StatCard = ({ title, value, icon, badge, sub }: StatCardProps) => (
  <div className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
    <div className="flex items-start justify-between gap-4">
      <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-primary-bg text-primary">
        {icon}
      </div>
      {badge ? (
        <span className={badge.direction === 'UP' ? 'text-sm font-semibold text-green-600' : 'text-sm font-semibold text-red-500'}>
          {badge.direction === 'UP' ? '↑' : '↓'} {badge.text}
        </span>
      ) : null}
    </div>
    <div className="mt-6">
      <p className="text-4xl font-bold tracking-tight text-ink">{value}</p>
      <p className="mt-1 text-sm text-ink-muted">{title}</p>
      {sub ? <p className="mt-2 text-sm text-ink-muted">{sub}</p> : null}
    </div>
  </div>
)
