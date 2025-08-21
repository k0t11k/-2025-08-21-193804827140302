/** @type {import('tailwindcss').Config} */
     module.exports = {
       content: [
         "./src/**/*.{js,jsx,ts,tsx}",
       ],
       theme: {
         extend: {
           colors: {
             primary: '#1a202c', // Dark blue from internetcomputer.org
             secondary: '#4a90e2', // Light blue
             accent: '#f6ad55', // Orange accent
           },
         },
       },
       plugins: [],
     }