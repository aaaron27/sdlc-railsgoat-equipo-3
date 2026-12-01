# frozen_string_literal: true
class UsersController < ApplicationController
  skip_before_action :has_info
  skip_before_action :authenticated, only: [:new, :create]

  def new
    @user = User.new
  end

  def create
    user = User.new(user_params)
    if user.save
      session[:user_id] = user.id
      redirect_to home_dashboard_index_path
    else
      @user = user
      flash[:error] = user.errors.full_messages.to_sentence
      redirect_to :signup
    end
  end

  def account_settings
    @user = current_user
  end

  def update
    if (params[:id].present? && params[:id].to_i != current_user.id) ||
       (params.dig(:user, :id).present? && params.dig(:user, :id).to_i != current_user.id)
      respond_to do |format|
        format.html do
          flash[:error] = "Access denied!"
          redirect_to user_account_settings_path(user_id: current_user.id)
        end
        format.json { render json: { error: "Forbidden" }, status: :forbidden }
      end
      return
    end

    message = false
    user = current_user

    if user.update(user_params_without_password)
      if params.dig(:user, :password).present? && (params.dig(:user, :password) == params.dig(:user, :password_confirmation))
        user.password = params.dig(:user, :password)
      end
      message = true if user.save!
      respond_to do |format|
        format.html { redirect_to user_account_settings_path(user_id: current_user.id) }
        format.json { render json: { msg: message ? "success" : "false" } }
      end
    else
      respond_to do |format|
        format.html do
          flash[:error] = "Could not update user!"
          redirect_to user_account_settings_path(user_id: current_user.id)
        end
        format.json { render json: { msg: "false" }, status: :unprocessable_entity }
      end
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :first_name, :last_name, :password, :password_confirmation)
  end

  def user_params_without_password
    params.require(:user).permit(:email, :first_name, :last_name)
  end
end
