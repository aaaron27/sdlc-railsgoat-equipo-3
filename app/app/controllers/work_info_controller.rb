# frozen_string_literal: true
class WorkInfoController < ApplicationController
  def index
    if params[:user_id].to_i != current_user.id
      flash[:error] = "Sorry, no user with that user id exists"
      redirect_to user_work_info_index_path(user_id: current_user.id)
      return
    end

    @user = current_user
    if @user.admin
      flash[:error] = "Sorry, no user with that user id exists"
      redirect_to home_dashboard_index_path
    end
  end

end
