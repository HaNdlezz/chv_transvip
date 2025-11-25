class EmployeeJob < ApplicationJob
  queue_as :default

  def perform(*args)
    Rake::Task['chv_sync:employee_extractor'].invoke
  end
end