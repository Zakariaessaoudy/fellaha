import { isAxiosError } from 'axios'
import { useState } from 'react'
import { useLogin } from '../hooks/useAuth'

export const LoginPage = () => {
  const login = useLogin()
  const [email, setEmail] = useState('admin1@fellaha.com')
  const [password, setPassword] = useState('password123')

  const errorMessage =
    login.error && isAxiosError(login.error)
      ? (((login.error.response?.data as { message?: string; error?: string } | undefined)?.message ??
          (login.error.response?.data as { message?: string; error?: string } | undefined)?.error) ??
        'Connexion impossible.')
      : ''

  return (
    <div className="flex min-h-screen items-center justify-center bg-primary px-4">
      <div className="w-full max-w-[420px] rounded-2xl bg-white p-10 shadow-2xl">
        <h1 className="text-3xl font-bold text-primary">FELLah Admin</h1>
        <p className="mt-2 text-sm text-ink-muted">
          Connectez-vous a votre espace d'administration.
        </p>
        <p className="mt-1 text-xs text-ink-muted">
          Comptes seedes backend: admin1@fellaha.com ou admin2@fellaha.com
        </p>

        <form
          className="mt-8 space-y-4"
          onSubmit={(event) => {
            event.preventDefault()
            login.mutate({ email, password })
          }}
        >
          <input
            type="email"
            value={email}
            onChange={(event) => setEmail(event.target.value)}
            placeholder="Email"
            className="h-12 w-full rounded-xl border border-border px-4 text-sm text-ink outline-none focus:border-primary focus:ring-2 focus:ring-primary-bg"
          />
          <input
            type="password"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
            placeholder="Mot de passe"
            className="h-12 w-full rounded-xl border border-border px-4 text-sm text-ink outline-none focus:border-primary focus:ring-2 focus:ring-primary-bg"
          />
          {errorMessage ? <p className="text-sm font-medium text-red-500">{errorMessage}</p> : null}
          <button
            type="submit"
            disabled={login.isPending}
            className="h-12 w-full rounded-xl bg-primary text-sm font-semibold text-white transition hover:bg-primary-light disabled:opacity-60"
          >
            {login.isPending ? 'Connexion...' : 'Se connecter'}
          </button>
        </form>
      </div>
    </div>
  )
}
