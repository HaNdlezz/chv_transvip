export const syncButton = (text, textColor) => {
  return `
    <button id="cost_center-sync-btn" type="button" class="bg-gray-200 transition duration-150 ease-in-out focus:outline-none border border-transparent focus:ring-2 focus:ring-offset-2 focus:ring-indigo-700 hover:bg-gray-300 rounded ${textColor} px-5 h-8 flex items-center text-sm" disabled="">
      ${text}
    </button>
  `
};