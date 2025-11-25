module ErrorsHelper
  def border(resource, field)
    errors = resource.errors.messages
    return 'border-gray-200' if errors[field].blank?

    'border-red-500'
  end
end
