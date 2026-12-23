/** @type {import('tailwindcss').Config} */
module.exports = {
  darkMode: ['class'],
  content: [
    './src/pages/**/*.{js,ts,jsx,tsx}',
    './src/components/**/*.{js,ts,jsx,tsx}',
  ],
  theme: {
    extend: {
      colors: {
        primary: '#101D36', // Midnight Navy
        secondary: '#4263EB', // Electric Blue
        accent: '#A5B4FC', // Soft Indigo
        light: '#F5F7FB', // Cloud White
      },
    },
  },
  plugins: [require('tailwindcss-animate')],
}