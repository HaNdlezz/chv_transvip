const colors = require("tailwindcss/colors");

/** @type {import('tailwindcss').Config} */
module.exports = {
  theme: {
    screens: {
      xs: "320px",
      sm: "640px", // overrided of 640px
      md: "768px",
      lg: "1024px",
      xl: "1280px",
      "2xl": "1536px",
    },
    extend: {
      textColor: {
        green: colors.green,
        red: colors.red,
        yellow: colors.yellow,
        "light-blue": colors.sky,
        cyan: colors.cyan,
        ...colors,
      },
    },
  },
  darkMode: "class",
  content: [
    "./app/views/**/*",
    "./app/helpers/**/*.rb",
    "./app/assets/stylesheets/**/*.css",
    "./app/assets/stylesheets/**/*.scss",
    "./app/assets/stylesheets/*.css",
    "./app/assets/stylesheets/*.scss",
    "./app/javascript/**/*.js",
    "./node_modules/tw-elements/dist/js/**/*.js",
  ],
  plugins: [
    require("@tailwindcss/typography"),
    require("@tailwindcss/forms"),
    require("@tailwindcss/aspect-ratio"),
    require("flowbite/plugin"),
    require("tw-elements/dist/plugin.cjs"),
  ],
};
