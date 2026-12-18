Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins(/\Ahttp:\/\/[^\/]+:3000\z/)
    resource "*", headers: :any, methods: %i[get post options]
  end
end