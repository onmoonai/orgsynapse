class SessionsController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :new, :create ]
  layout "public"

  def new
  end

  def create
    user = User.unscoped.find_by(email: params[:email].to_s.downcase.strip)

    if user&.authenticate(params[:password])
      session[:user_id] = user.id
      redirect_to root_path, notice: "Welcome back, #{user}."
    else
      flash.now[:alert] = "Invalid email or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session.delete(:user_id)
    redirect_to sign_in_path, notice: "Signed out."
  end
end
