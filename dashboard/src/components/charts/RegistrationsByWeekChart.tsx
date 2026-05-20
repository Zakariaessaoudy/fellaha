import { Bar, BarChart, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts'
import { useRegistrationsByWeek } from '../../hooks/useDashboard'
import { LoadingSkeleton } from '../ui/LoadingSkeleton'

interface TooltipPayload {
  value: number
  payload: {
    label: string
  }
}

const ChartTooltip = ({
  active,
  payload,
}: {
  active?: boolean
  payload?: TooltipPayload[]
}) => {
  if (!active || !payload || payload.length === 0) {
    return null
  }

  return (
    <div className="rounded-2xl border border-border bg-white px-3 py-2 shadow-lg">
      <p className="text-sm font-semibold text-ink">{payload[0].payload.label}</p>
      <p className="text-sm text-ink-muted">{payload[0].value} inscriptions</p>
    </div>
  )
}

export const RegistrationsByWeekChart = () => {
  const { data, isLoading } = useRegistrationsByWeek('30d')

  if (isLoading) {
    return <LoadingSkeleton className="h-[220px] w-full rounded-2xl" />
  }

  return (
    <div className="relative">
      <span className="absolute right-0 top-0 rounded-full bg-primary-bg px-3 py-1 text-xs font-medium text-primary">
        Derniers 30 jours
      </span>
      <ResponsiveContainer width="100%" height={220}>
        <BarChart data={data?.series ?? []}>
          <XAxis dataKey="label" axisLine={false} tickLine={false} tick={{ fontSize: 11 }} />
          <YAxis hide />
          <Tooltip cursor={{ fill: 'var(--fellah-primary-soft)' }} content={<ChartTooltip />} />
          <Bar dataKey="value" fill="var(--fellah-primary)" radius={[4, 4, 0, 0]} />
        </BarChart>
      </ResponsiveContainer>
    </div>
  )
}
