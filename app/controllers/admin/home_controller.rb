# flash.now[:error] = { timeout: 5, title: 'Testing success alert', body: 'You can find me in app/controllers/admin/home_controller.rb.', countdown: true }
# flash.now[:alert] = { timeout: 5, title: 'Testing success alert', body: 'You can find me in app/controllers/admin/home_controller.rb.', countdown: true }
# flash.now[:other] = { timeout: 5, title: 'Testing success alert', body: 'You can find me in app/controllers/admin/home_controller.rb.', countdown: true }
# flash.now[:success] = { timeout: 5, title: 'Testing success alert', body: 'You can find me in app/controllers/admin/home_controller.rb.', countdown: true }

module Admin
  class HomeController < AdminController
    def index
    end
  end
end