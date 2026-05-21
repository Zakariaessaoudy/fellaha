import { Pencil, Plus, Trash2 } from 'lucide-react'
import { useState } from 'react'
import { DataTable } from '../components/ui/DataTable'
import { Modal } from '../components/ui/Modal'
import {
  useCategories,
  useCreateCategory,
  useDeleteCategory,
  useUpdateCategory,
} from '../hooks/useCategories'
import type { Category } from '../types'

const emptyForm = {
  name: '',
  slug: '',
  description: '',
}

export const CategoriesPage = () => {
  const { data, isLoading } = useCategories()
  const createCategory = useCreateCategory()
  const updateCategory = useUpdateCategory()
  const deleteCategory = useDeleteCategory()

  const [modalOpen, setModalOpen] = useState(false)
  const [editing, setEditing] = useState<Category | null>(null)
  const [form, setForm] = useState(emptyForm)

  const openCreate = () => {
    setEditing(null)
    setForm(emptyForm)
    setModalOpen(true)
  }

  const openEdit = (category: Category) => {
    setEditing(category)
    setForm({ name: category.name, slug: category.slug, description: category.name })
    setModalOpen(true)
  }

  return (
    <div className="space-y-5">
      <div className="flex justify-end">
        <button
          type="button"
          onClick={openCreate}
          className="inline-flex h-11 items-center gap-2 rounded-xl bg-primary px-4 text-sm font-medium text-white hover:bg-primary-light"
        >
          <Plus className="h-4 w-4" />
          Nouvelle categorie
        </button>
      </div>

      <DataTable
        loading={isLoading}
        data={data?.items ?? []}
        columns={[
          { key: 'name', label: 'Nom' },
          { key: 'slug', label: 'Slug' },
          { key: 'productCount', label: 'Nb produits' },
          {
            key: 'id',
            label: 'Actions',
            render: (_, row) => (
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  className="rounded-lg p-2 hover:bg-surface-muted"
                  onClick={() => openEdit(row)}
                >
                  <Pencil className="h-4 w-4 text-primary" />
                </button>
                <button
                  type="button"
                  className="rounded-lg p-2 hover:bg-surface-muted"
                  onClick={() => {
                    if (window.confirm(`Supprimer ${row.name} ?`)) {
                      deleteCategory.mutate(row.id)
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

      <Modal
        open={modalOpen}
        title={editing ? 'Modifier la categorie' : 'Nouvelle categorie'}
        onClose={() => setModalOpen(false)}
      >
        <form
          className="space-y-4"
          onSubmit={(event) => {
            event.preventDefault()

            if (editing) {
              updateCategory.mutate(
                {
                  id: editing.id,
                  payload: form,
                },
                { onSuccess: () => setModalOpen(false) },
              )
            } else {
              createCategory.mutate(form, { onSuccess: () => setModalOpen(false) })
            }
          }}
        >
          <input
            value={form.name}
            onChange={(event) => setForm({ ...form, name: event.target.value })}
            placeholder="Nom"
            className="h-11 w-full rounded-xl border border-border px-4 outline-none focus:border-primary"
          />
          <input
            value={form.slug}
            onChange={(event) => setForm({ ...form, slug: event.target.value })}
            placeholder="Slug"
            className="h-11 w-full rounded-xl border border-border px-4 outline-none focus:border-primary"
          />
          <textarea
            value={form.description}
            onChange={(event) => setForm({ ...form, description: event.target.value })}
            rows={4}
            placeholder="Description"
            className="w-full rounded-xl border border-border px-4 py-3 outline-none focus:border-primary"
          />
          <button
            type="submit"
            className="rounded-xl bg-primary px-5 py-3 text-sm font-medium text-white hover:bg-primary-light"
          >
            Enregistrer
          </button>
        </form>
      </Modal>
    </div>
  )
}
