module ApplicationHelper
  def edit?
    params[:action].in?(%w[edit update])
  end

  def index?
    params[:action].in?(%w[index])
  end

  def embedded_svg(filename, options = {})
    doc = "<!-- SVG #{filename} not found -->"
    assets = Rails.application.assets

    if assets && assets.respond_to?(:find_asset)
      asset = assets.find_asset(filename)
  
      if asset
        file = asset.source.force_encoding("UTF-8")
        doc = Nokogiri::HTML::DocumentFragment.parse file
        svg = doc.at_css "svg"
        svg["class"] = options[:class] if options[:class].present?
      end
    end

    raw doc
  end

  def orr_number_to_currency(number)
    number_to_currency(number, unit: "$", separator: ",", delimiter: ".", format: "%u%n", negative_format: "(%u%n)", precision: 0)
  end
end
