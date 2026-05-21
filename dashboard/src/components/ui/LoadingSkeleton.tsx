interface LoadingSkeletonProps {
  className?: string
}

export const LoadingSkeleton = ({ className = '' }: LoadingSkeletonProps) => (
  <div className={`animate-pulse rounded-xl bg-surface-muted ${className}`} />
)
