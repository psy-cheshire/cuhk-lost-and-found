class SessionsController < ApplicationController
  def new
    redirect_to root_path if current_user
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if user&.authenticate(params[:password])
      return_to = session[:return_to]
      reset_session
      session[:user_id] = user.id
      redirect_to(return_to || destination_for(user), notice: "Signed in successfully.")
    else
      flash.now[:alert] = "Invalid CUHK email or password."
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "You have signed out."
  end

  private

  def destination_for(user)
    user.staff? ? staff_root_path : items_path
  end
end
