class ApplicationController < ActionController::Base
  helper_method :current_user

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def require_login
    return if current_user

    session[:return_to] = request.fullpath if request.get? || request.head?
    redirect_to new_session_path, alert: "Please sign in to continue."
  end

  def require_regular_user
    require_login
    return unless current_user
    return if current_user.regular_user?

    redirect_to root_path, alert: "Student accounts are required for this action."
  end

  def require_staff
    require_login
    return unless current_user
    return if current_user.staff?

    redirect_to root_path, alert: "Facility staff access is required."
  end
end
