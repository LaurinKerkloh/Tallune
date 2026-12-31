class ApplicationController < ActionController::Base
  include Authentication

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  # Frame requests get a minimal layout, and the filters put a frame's URL into the address bar. Without this, going
  # back could show the cached frame response as the page.
  before_action { response.headers["Vary"] = "Turbo-Frame" }
end
