class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  stale_when_importmap_changes

  before_action :authenticate_user!
  around_action :set_current_context

  helper_method :current_user, :current_tenant

  private

  def authenticate_user!
    return if current_user

  rescue_from_unauthenticated
  end

  def current_user
    Current.user ||= begin
      if session[:user_id]
        User.unscoped.find_by(id: session[:user_id])
      end
    end
  end

  def current_tenant
    Current.tenant ||= current_user&.tenant
  end

  # Everything inside a request runs with Current.tenant set, so
  # TenantScoped models only ever see this company's data.
  def set_current_context
    Current.user = current_user
    Current.tenant = current_tenant
    yield
  ensure
    Current.user = nil
    Current.tenant = nil
  end

  def rescue_from_unauthenticated
    redirect_to sign_in_path, alert: "Please sign in first."
  end

  def require_tenant!
    redirect_to new_onboarding_path, alert: "Create your company workspace first." unless current_tenant
  end
end
