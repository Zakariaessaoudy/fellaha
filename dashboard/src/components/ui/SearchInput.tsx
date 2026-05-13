import { Search } from 'lucide-react'
import { useEffect, useState } from 'react'

interface SearchInputProps {
  placeholder?: string
  value?: string
  onDebouncedChange: (value: string) => void
  delay?: number
}

export const SearchInput = ({
  placeholder = 'Rechercher...',
  value = '',
  onDebouncedChange,
  delay = 300,
}: SearchInputProps) => {
  const [internalValue, setInternalValue] = useState(value)

  useEffect(() => {
    const timeoutId = window.setTimeout(() => onDebouncedChange(internalValue), delay)
    return () => window.clearTimeout(timeoutId)
  }, [delay, internalValue, onDebouncedChange])

  return (
    <label className="flex h-11 w-full items-center gap-3 rounded-xl border border-border bg-white px-4 text-sm text-ink-muted shadow-sm">
      <Search className="h-4 w-4" />
      <input
        value={internalValue}
        onChange={(event) => setInternalValue(event.target.value)}
        placeholder={placeholder}
        className="w-full bg-transparent text-ink outline-none placeholder:text-ink-muted"
      />
    </label>
  )
}
