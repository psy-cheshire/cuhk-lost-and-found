class UsersController < ApplicationController
  def new
    redirect_to root_path if current_user
    @user = User.new
  end

  def create
    @user = User.new(
      name: params.dig(:user, :name),
      email: params.dig(:user, :email),
      password: params.dig(:user, :password),
      password_confirmation: params.dig(:user, :password_confirmation),
      role: "user"
    )

    if @user.save
      reset_session
      session[:user_id] = @user.id
      redirect_to items_path, notice: "Welcome to CUHK Lost & Found."
    else
      render :new, status: :unprocessable_content
    end
  end
end
