import { useSyncExternalStore } from 'react'

type ToastVariant = 'success' | 'error'

export interface ToastItem {
  id: number
  title: string
  message?: string
  variant: ToastVariant
}

type Listener = () => void

let toasts: ToastItem[] = []
const listeners = new Set<Listener>()

const emit = () => {
  listeners.forEach((listener) => listener())
}

const subscribe = (listener: Listener) => {
  listeners.add(listener)
  return () => listeners.delete(listener)
}

const getSnapshot = () => toasts

const push = (variant: ToastVariant, title: string, message?: string) => {
  const toast: ToastItem = {
    id: Date.now() + Math.floor(Math.random() * 1000),
    title,
    message,
    variant,
  }

  toasts = [...toasts, toast]
  emit()

  window.setTimeout(() => {
    toasts = toasts.filter((item) => item.id !== toast.id)
    emit()
  }, 3200)
}

export const toast = {
  success: (title: string, message?: string) => push('success', title, message),
  error: (title: string, message?: string) => push('error', title, message),
  dismiss: (id: number) => {
    toasts = toasts.filter((item) => item.id !== id)
    emit()
  },
}

export const useToast = () => {
  const items = useSyncExternalStore(subscribe, getSnapshot, getSnapshot)
  return { items, toast }
}
