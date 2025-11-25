module PaginationHelper
  def next_page_button
    <<-HTML
      <button class="text-gray-600 dark:text-gray-400 border-transparent border rounded focus:outline-none focus:ring-2 focus:ring-gray-500 cursor-pointer mt-1"
              aria-label="goto next page" role="button">
        <img class="transform rotate-180" src="https://tuk-cdn.s3.amazonaws.com/can-uploader/compact_table_with_actions_and_select-svg6.svg" alt="">
      </button>
    HTML
  end

  def previous_page_button
    <<-HTML
      <button class="text-gray-600 dark:text-gray-400 border-transparent border cursor-pointer rounded focus:outline-none focus:ring-2 focus:ring-gray-500 mt-1 ml-2"
              aria-label="Goto previous page" role="button">
        <img src="https://tuk-cdn.s3.amazonaws.com/can-uploader/compact_table_with_actions_and_select-svg6.svg" alt="">
      </button>
    HTML
  end
end
