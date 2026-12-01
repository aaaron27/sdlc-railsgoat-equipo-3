# frozen_string_literal: true
class AdminController < ApplicationController
  before_action :administrative
  skip_before_action :has_info

  def dashboard
  end

  def analytics
    if params[:field].nil?
      fields = "*"
    else
      fields = custom_fields.join(",")
    end

    if params[:ip]
      @analytics = Analytics.hits_by_ip(params[:ip], fields)
    else
      @analytics = Analytics.all
    end
  end

  def get_all_users
    @users = User.all
  end

  def get_user
    target_id = params[:admin_id].to_i
    @user = User.find_by(id: target_id)
    if @user
      arr = ["true", "false"]
      @admin_select = @user.admin ? arr : arr.reverse
    else
      flash[:error] = "User not found"
      redirect_to admin_get_all_users_path(current_user.id)
    end
  end

  def update_user
    target_id = params[:admin_id].to_i
    user = User.find_by(id: target_id)
    if user
      filtered_params = admin_user_params.to_h.reject { |k, v| (k == "password" || k == "password_confirmation") && v.blank? }

      user.assign_attributes(filtered_params)
      if is_admin? && params.dig(:user, :admin).present?
        user.admin = ActiveModel::Type::Boolean.new.cast(params.dig(:user, :admin))
      end
      user.save!
      flash[:success] = "User updated successfully"
      redirect_to admin_get_all_users_path(current_user.id)
    else
      flash[:error] = "User not found"
      redirect_to admin_get_all_users_path(current_user.id)
    end
  end

  def delete_user
    target_id = params[:admin_id].to_i
    user = User.find_by(id: target_id)
    if user && !(current_user.id == user.id)
      # Call destroy here so that all association records w/ id are destroyed as well
      # Example user.retirement records would be destroyed
      user.destroy
      flash[:success] = "User deleted successfully"
    else
      flash[:error] = "Cannot delete this user"
    end
    redirect_to admin_get_all_users_path(current_user.id)
  end

  private

  def admin_user_params
    params.require(:user).permit(:email, :first_name, :last_name, :password, :password_confirmation)
  end

  def custom_fields
    params.require(:field).keys
  end
  helper_method :custom_fields
end
