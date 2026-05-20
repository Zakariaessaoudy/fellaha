import { Bar, BarChart, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts'
import { useOrdersByDay } from '../../hooks/useDashboard'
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
      <p className="text-sm text-ink-muted">{payload[0].value} commandes</p>
    </div>
  )
}

export const OrdersByDayChart = () => {
  const { data, isLoading } = useOrdersByDay('7d')

  if (isLoading) {
    return <LoadingSkeleton className="h-[220px] w-full rounded-2xl" />
  }

  return (
    <ResponsiveContainer width="100%" height={220}>
      <BarChart data={data?.series ?? []}>
        <XAxis dataKey="label" axisLine={false} tickLine={false} tick={{ fontSize: 11 }} />
        <YAxis hide />
        <Tooltip cursor={{ fill: 'var(--fellah-primary-accent-soft)' }} content={<ChartTooltip />} />
        <Bar dataKey="value" fill="var(--fellah-primary-accent)" radius={[4, 4, 0, 0]} />
      </BarChart>
    </ResponsiveContainer>
  )
}
