# SaaS onboarding: a new company (tenant) plus its owner user.
class OnboardingController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :new, :create ]
  layout "public"

  def new
    @tenant = Tenant.new
    @user = User.new
  end

  def create
    @tenant = Tenant.new(name: params[:tenant_name], market: params[:market])
    @user = User.new(email: params[:email],
                     display_name: params[:display_name],
                     password: params[:password],
                     password_confirmation: params[:password_confirmation])

    if @tenant.save && @user.update(tenant: @tenant, role: "owner")
      session[:user_id] = @user.id
      redirect_to root_path, notice: "#{@tenant} is ready — welcome to orgsynapse."
    else
      (@tenant.errors.full_messages + @user.errors.full_messages).uniq
        .each { |m| @user.errors.add(:base, m) }
      render :new, status: :unprocessable_entity
    end
  end
end
