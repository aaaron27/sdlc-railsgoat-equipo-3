# frozen_string_literal: true
class SessionsController < ApplicationController
  LOGIN_RATE_LIMIT_STORE = ActiveSupport::Cache::MemoryStore.new

  skip_before_action :has_info
  skip_before_action :authenticated, only: [:new, :create]

  rate_limit to: 10,
             within: 1.minute,
             by: -> { "#{request.remote_ip}:#{params[:email].to_s.strip.downcase}" },
             only: :create,
             store: LOGIN_RATE_LIMIT_STORE,
             with: -> { render plain: "Too Many Requests", status: :too_many_requests }

  def new
    @url = params[:url]
    redirect_to home_dashboard_index_path if current_user
  end

  def create
    path = params[:url].present? ? params[:url] : home_dashboard_index_path
    begin
      # Normalize the email address, why not
      user = User.authenticate(params[:email].to_s.strip.downcase, params[:password])
    rescue RuntimeError => e
      # don't do ANYTHING
    end

    if user
      if params[:remember_me]
        cookies.permanent[:auth_token] = user.auth_token
      else
        session[:user_id] = user.id
      end
      redirect_to path
    else
      flash[:error] = e.message
      render "sessions/new"
    end
  end

  def destroy
    cookies.delete(:auth_token)
    reset_session
    redirect_to root_path
  end
end
