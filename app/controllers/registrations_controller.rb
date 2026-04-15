class RegistrationsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:new, :create]
  layout "auth"

  def new
    redirect_to root_path if current_user
    @user = User.new
  end

  def create
    if User.count > 0
      flash.now[:alert] = "Registration is closed. Only one user is allowed."
      @user = User.new
      return render :new, status: :unprocessable_entity
    end

    @user = User.new(user_params)
    if @user.save
      session[:user_id] = @user.id
      redirect_to root_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password)
  end
end
