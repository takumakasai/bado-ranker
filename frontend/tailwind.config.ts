import type { Config } from 'tailwindcss'

export default <Partial<Config>>{
  content: [
    './components/**/*.{vue,js,ts}',
    './layouts/**/*.vue',
    './pages/**/*.vue',
    './composables/**/*.{js,ts}',
    './utils/**/*.{js,ts}',
    './plugins/**/*.{js,ts}',
    './app.vue',
    './error.vue',
  ],
  theme: {
    extend: {
      colors: {
        forest: {
          50: '#f0f7f2',
          100: '#dbeee1',
          200: '#b8ddc4',
          300: '#8bc6a0',
          400: '#5aab79',
          500: '#38915c',
          600: '#277548',
          700: '#1f5e3b',
          800: '#194b30',
          900: '#14532d',
          950: '#0a2b17',
        },
        gold: {
          50: '#fdf9ec',
          100: '#faf0ca',
          200: '#f5e090',
          300: '#efcb5c',
          400: '#e6b73a',
          500: '#d4af37',
          600: '#b8912a',
          700: '#93701f',
          800: '#78591e',
          900: '#654a1d',
        },
      },
      keyframes: {
        'fade-in': {
          '0%': { opacity: '0' },
          '100%': { opacity: '1' },
        },
        'slide-up': {
          '0%': { opacity: '0', transform: 'translateY(16px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },
        pop: {
          '0%': { opacity: '0', transform: 'scale(0.5)' },
          '60%': { opacity: '1', transform: 'scale(1.08)' },
          '100%': { opacity: '1', transform: 'scale(1)' },
        },
        shine: {
          '0%': { transform: 'translateX(-100%)' },
          '100%': { transform: 'translateX(100%)' },
        },
      },
      animation: {
        'fade-in': 'fade-in 0.4s ease-out both',
        'slide-up': 'slide-up 0.5s cubic-bezier(0.16,1,0.3,1) both',
        pop: 'pop 0.6s cubic-bezier(0.34,1.56,0.64,1) both',
        shine: 'shine 1.6s linear infinite',
      },
    },
  },
  plugins: [],
}
