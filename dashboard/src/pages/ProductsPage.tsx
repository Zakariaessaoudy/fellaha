import { Edit3, Plus, Power, Trash2 } from 'lucide-react'
import { useState } from 'react'
import { DataTable } from '../components/ui/DataTable'
import { Modal } from '../components/ui/Modal'
import { Pagination } from '../components/ui/Pagination'
import { SearchInput } from '../components/ui/SearchInput'
import { StatusBadge } from '../components/ui/StatusBadge'
import { useCategories } from '../hooks/useCategories'
import {
  useCreateProduct,
  useDeleteProduct,
  useProducts,
  useUpdateProduct,
  useUpdateProductStatus,
} from '../hooks/useProducts'
import { formatCurrency } from '../utils/formatters'
import type { ProductItem, ProductStatus } from '../types'

const emptyForm = {
  name: '',
  description: '',
  categoryId: 1,
  farmerId: 0,
  price: 0,
  currency: 'MAD',
  stock: 0,
  unit: 'KG',
  status: 'ACTIVE' as ProductStatus,
}

export const ProductsPage = () => {
  const [page, setPage] = useState(1)
  const [search, setSearch] = useState('')
  const [status, setStatus] = useState<ProductStatus | ''>('')
  const [category, setCategory] = useState<number | ''>('')
  const [modalOpen, setModalOpen] = useState(false)
  const [editingProduct, setEditingProduct] = useState<ProductItem | null>(null)
  const [form, setForm] = useState(emptyForm)

  const { data, isLoading } = useProducts({ page, size: 10, search, status, category })
  const { data: categories } = useCategories()
  const createProduct = useCreateProduct()
  const updateProduct = useUpdateProduct()
  const updateStatus = useUpdateProductStatus()
  const deleteProduct = useDeleteProduct()

  const openCreateModal = () => {
    setEditingProduct(null)
    setForm(emptyForm)
    setModalOpen(true)
  }

  const openEditModal = (product: ProductItem) => {
    setEditingProduct(product)
    const categoryId = categories?.items.find((item) => item.name === product.category)?.id ?? 1
    setForm({
      name: product.name,
      description: product.name,
      categoryId,
      farmerId: 0,
      price: product.price,
      currency: product.currency,
      stock: product.stock,
      unit: 'KG',
      status: product.status,
    })
    setModalOpen(true)
  }

  return (
    <div className="space-y-5">
      <div className="flex flex-col gap-4 xl:flex-row xl:items-center xl:justify-between">
        <div className="grid flex-1 grid-cols-1 gap-4 md:grid-cols-3">
          <SearchInput
            placeholder="Rechercher un produit..."
            onDebouncedChange={(value) => {
              setPage(1)
              setSearch(value)
            }}
          />
          <select
            value={category}
            onChange={(event) => {
              setPage(1)
              setCategory(event.target.value ? Number(event.target.value) : '')
            }}
            className="h-11 rounded-xl border border-border bg-white px-4 text-sm text-ink outline-none"
          >
            <option value="">Toutes les categories</option>
            {categories?.items.map((item) => (
              <option key={item.id} value={item.id}>
                {item.name}
              </option>
            ))}
          </select>
          <select
            value={status}
            onChange={(event) => {
              setPage(1)
              setStatus(event.target.value as ProductStatus | '')
            }}
            className="h-11 rounded-xl border border-border bg-white px-4 text-sm text-ink outline-none"
          >
            <option value="">Tous les statuts</option>
            <option value="ACTIVE">Active</option>
            <option value="INACTIVE">Inactive</option>
          </select>
        </div>

        <button
          type="button"
          onClick={openCreateModal}
          className="inline-flex h-11 items-center justify-center gap-2 rounded-xl bg-primary px-4 text-sm font-medium text-white hover:bg-primary-light"
        >
          <Plus className="h-4 w-4" />
          Nouveau produit
        </button>
      </div>

      <DataTable
        loading={isLoading}
        data={data?.items ?? []}
        columns={[
          { key: 'name', label: 'Nom' },
          { key: 'category', label: 'Categorie' },
          { key: 'farmer', label: 'Agriculteur' },
          {
            key: 'price',
            label: 'Prix',
            render: (value, row) => formatCurrency(value as number, row.currency),
          },
          { key: 'stock', label: 'Stock' },
          {
            key: 'status',
            label: 'Statut',
            render: (value) => <StatusBadge status={value as ProductStatus} />,
          },
          { key: 'rating', label: 'Note' },
          {
            key: 'id',
            label: 'Actions',
            render: (_, row) => (
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  title="Modifier"
                  className="rounded-lg p-2 hover:bg-surface-muted"
                  onClick={() => openEditModal(row)}
                >
                  <Edit3 className="h-4 w-4 text-primary" />
                </button>
                <button
                  type="button"
                  title={row.status === 'ACTIVE' ? 'Desactiver' : 'Activer'}
                  className="rounded-lg p-2 hover:bg-surface-muted"
                  onClick={() =>
                    updateStatus.mutate({
                      id: row.id,
                      status: row.status === 'ACTIVE' ? 'INACTIVE' : 'ACTIVE',
                    })
                  }
                >
                  <Power className="h-4 w-4 text-ink-muted" />
                </button>
                <button
                  type="button"
                  title="Supprimer"
                  className="rounded-lg p-2 hover:bg-surface-muted"
                  onClick={() => {
                    if (window.confirm(`Supprimer ${row.name} ?`)) {
                      deleteProduct.mutate(row.id)
                    }
                  }}
                >
                  <Trash2 className="h-4 w-4 text-red-500" />
                </button>
              </div>
            ),
          },
        ]}
      />

      <Pagination page={page} totalPages={data?.totalPages ?? 1} onPageChange={setPage} />

      <Modal
        open={modalOpen}
        title={editingProduct ? 'Modifier le produit' : 'Nouveau produit'}
        onClose={() => setModalOpen(false)}
      >
        <form
          className="space-y-4"
          onSubmit={(event) => {
            event.preventDefault()

            if (editingProduct) {
              updateProduct.mutate(
                {
                  id: editingProduct.id,
                  payload: {
                    name: form.name,
                    price: form.price,
                    stock: form.stock,
                  },
                },
                {
                  onSuccess: () => setModalOpen(false),
                },
              )
            } else {
              createProduct.mutate(form, {
                onSuccess: () => setModalOpen(false),
              })
            }
          }}
        >
          <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
            <input
              value={form.name}
              onChange={(event) => setForm({ ...form, name: event.target.value })}
              placeholder="Nom du produit"
              className="h-11 rounded-xl border border-border px-4 outline-none focus:border-primary"
            />
            <select
              value={form.categoryId}
              onChange={(event) => setForm({ ...form, categoryId: Number(event.target.value) })}
              className="h-11 rounded-xl border border-border px-4 outline-none focus:border-primary"
            >
              {categories?.items.map((item) => (
                <option key={item.id} value={item.id}>
                  {item.name}
                </option>
              ))}
            </select>
            <input
              value={form.price}
              type="number"
              onChange={(event) => setForm({ ...form, price: Number(event.target.value) })}
              placeholder="Prix"
              className="h-11 rounded-xl border border-border px-4 outline-none focus:border-primary"
            />
            <input
              value={form.stock}
              type="number"
              onChange={(event) => setForm({ ...form, stock: Number(event.target.value) })}
              placeholder="Stock"
              className="h-11 rounded-xl border border-border px-4 outline-none focus:border-primary"
            />
            <input
              value={form.farmerId || ''}
              type="number"
              onChange={(event) => setForm({ ...form, farmerId: Number(event.target.value) })}
              placeholder="ID Fellah (vide = demo)"
              className="h-11 rounded-xl border border-border px-4 outline-none focus:border-primary"
            />
            <select
              value={form.unit}
              onChange={(event) => setForm({ ...form, unit: event.target.value })}
              className="h-11 rounded-xl border border-border px-4 outline-none focus:border-primary"
            >
              <option value="KG">KG</option>
              <option value="UNITE">Unité</option>
              <option value="LITRE">Litre</option>
              <option value="BOTTE">Botte</option>
              <option value="CAISSE">Caisse</option>
            </select>
          </div>
          <textarea
            value={form.description}
            onChange={(event) => setForm({ ...form, description: event.target.value })}
            rows={4}
            placeholder="Description"
            className="w-full rounded-xl border border-border px-4 py-3 outline-none focus:border-primary"
          />
          <button
            type="submit"
            className="inline-flex h-11 items-center justify-center rounded-xl bg-primary px-5 text-sm font-medium text-white hover:bg-primary-light"
          >
            {editingProduct ? 'Enregistrer' : 'Creer'}
          </button>
        </form>
      </Modal>
    </div>
  )
}
