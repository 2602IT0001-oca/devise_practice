class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(
      :sign_up,
      keys: [ :name ]
    )

    devise_parameter_sanitizer.permit(
      :account_update,
      keys: [ :name ]
    )
  end

  def after_sign_in_path_for(resource)
    mypage_path
  end

  def after_sign_out_path_for(resource_or_scope)
    root_path
  end

  private

  # Codespaces can forward a localhost Origin alongside the external HTTPS host.
  # Rails still verifies the authenticity token independently.
  def valid_request_origin?
    super || (request.origin == "https://localhost:3000" &&
      request.base_url == Rails.configuration.x.codespaces_origin)
  end
end
