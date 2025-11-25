module Notificable
  extend ActiveSupport::Concern

  def notify(action)
    GeneralNotifier.with(
      record: self,
      params: {
        class_name: self.class.name,
        message: notify_message(action),
      },
      message: notify_message(action))
      .deliver(notify_to)
  end
end