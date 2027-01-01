ReActionView.configure do |config|
  config.intercept_erb = true
  config.dev_server_port = ENV["HERB_DEV_PORT"]
end
