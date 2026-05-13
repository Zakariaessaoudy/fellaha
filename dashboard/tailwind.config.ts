import type { Config } from 'tailwindcss'

const config: Config = {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        primary: {
          DEFAULT: '#1a4731',
          light: '#2d6a4f',
          accent: '#52b788',
          bg: '#e8f5e9',
        },
        surface: {
          DEFAULT: '#ffffff',
          muted: '#f5f5f5',
        },
        border: '#e0e0e0',
        ink: {
          DEFAULT: '#1a1a1a',
          muted: '#6b7280',
        },
      },
    },
  },
}

export default config
