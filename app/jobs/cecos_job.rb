class CecosJob < ApplicationJob
  def perform
    Rake::Task['chv_sync:cecos_extractor'].invoke
  end
end