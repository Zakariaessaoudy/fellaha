import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { QueryClientProvider } from '@tanstack/react-query'
import { BrowserRouter } from 'react-router-dom'
import './index.css'
import { ToastViewport } from './components/ui/ToastViewport'
import { AppRouter } from './router/AppRouter'
import { queryClient } from './utils/queryClient'

const rootElement = document.getElementById('root')

if (!rootElement) {
  throw new Error('Root element not found.')
}

const root = createRoot(rootElement)

const renderApp = () => {
  root.render(
    <StrictMode>
      <QueryClientProvider client={queryClient}>
        <BrowserRouter
          future={{
            v7_startTransition: true,
            v7_relativeSplatPath: true,
          }}
        >
          <AppRouter />
          <ToastViewport />
        </BrowserRouter>
      </QueryClientProvider>
    </StrictMode>,
  )
}

renderApp()
