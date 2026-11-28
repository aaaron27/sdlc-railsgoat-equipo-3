class UsersController < ApplicationController
  def update_vulnerable
    # ruleid: idor-busqueda-directa-usuario
    user = User.find(params[:id])
    user.update(user_params)
  end

  def work_info_vulnerable
    # ruleid: idor-busqueda-directa-usuario
    info = WorkInfo.find_by(user_id: params[:user_id])
    # ruleid: idor-busqueda-directa-usuario
    @user = User.find_by(id: params[:user_id])
    render json: info
  end

  def pay_y_api_vulnerables
    # ruleid: idor-busqueda-directa-usuario
    pay = Pay.find_by_id(params[:id])
    # ruleid: idor-busqueda-directa-usuario
    record = model.find(params[:id])
    render json: [pay, record]
  end

  def update_seguro
    # ok: idor-busqueda-directa-usuario
    user = current_user
    user.update(user_params)
  end

  def work_info_seguro
    # ok: idor-busqueda-directa-usuario
    info = current_user.work_info
    # ok: idor-busqueda-directa-usuario
    pay = current_user.pays.find_by(id: params[:id])
    render json: [info, pay]
  end
end