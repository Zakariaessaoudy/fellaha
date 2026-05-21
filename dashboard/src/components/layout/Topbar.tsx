import { Search } from 'lucide-react'
import { useState } from 'react'
import { useGlobalSearch } from '../../hooks/useSearch'
import { NotificationDropdown } from '../ui/NotificationDropdown'

interface TopbarProps {
  segments: string[]
}

export const Topbar = ({ segments }: TopbarProps) => {
  const [searchOpen, setSearchOpen] = useState(false)
  const [query, setQuery] = useState('')
  const { data } = useGlobalSearch(query)

  return (
    <header className="flex h-16 items-center justify-between border-b border-border bg-white px-6">
      <div className="flex items-center gap-2 text-sm text-ink-muted">
        {segments.map((segment, index) => (
          <div key={segment} className="flex items-center gap-2">
            <span className={index === segments.length - 1 ? 'font-semibold text-ink' : ''}>{segment}</span>
            {index < segments.length - 1 ? <span className="text-ink-muted">›</span> : null}
          </div>
        ))}
      </div>

      <div className="flex items-center gap-2">
        <div className="relative">
          <button
            type="button"
            onClick={() => setSearchOpen((value) => !value)}
            className="rounded-full p-2 text-ink transition hover:bg-surface-muted"
          >
            <Search className="h-5 w-5" />
          </button>

          {searchOpen ? (
            <div className="absolute right-0 top-12 z-30 w-96 rounded-2xl border border-border bg-white p-4 shadow-xl">
              <input
                value={query}
                onChange={(event) => setQuery(event.target.value)}
                placeholder="Rechercher un utilisateur, produit ou commande"
                className="h-11 w-full rounded-xl border border-border px-4 text-sm text-ink outline-none focus:border-primary"
              />
              {query.trim().length > 0 ? (
                <div className="mt-4 space-y-4 text-sm">
                  <div>
                    <p className="mb-2 font-semibold text-ink">Utilisateurs</p>
                    <div className="space-y-2">
                      {data?.results.users.slice(0, 3).map((user) => (
                        <div key={user.id} className="rounded-xl bg-surface-muted px-3 py-2">
                          {user.fullName}
                        </div>
                      ))}
                    </div>
                  </div>
                  <div>
                    <p className="mb-2 font-semibold text-ink">Produits</p>
                    <div className="space-y-2">
                      {data?.results.products.slice(0, 3).map((product) => (
                        <div key={product.id} className="rounded-xl bg-surface-muted px-3 py-2">
                          {product.name}
                        </div>
                      ))}
                    </div>
                  </div>
                  <div>
                    <p className="mb-2 font-semibold text-ink">Commandes</p>
                    <div className="space-y-2">
                      {data?.results.orders.slice(0, 3).map((order) => (
                        <div key={order.id} className="rounded-xl bg-surface-muted px-3 py-2">
                          {order.id}
                        </div>
                      ))}
                    </div>
                  </div>
                </div>
              ) : null}
            </div>
          ) : null}
        </div>
        <NotificationDropdown />
      </div>
    </header>
  )
}
