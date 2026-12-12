class SessionsController < ApplicationController
  rate_limit to: 10, within: 5.minutes, only: :create

  def new
  end

  def create
    email = params[:email].to_s
    password = params[:password].to_s
    user = User.authenticate_by(email: email, password: password) if email.bytesize <= 254 && password.bytesize <= 72
    if user
      reset_session
      session[:user_id] = user.id
      redirect_to root_path, status: :see_other
    else
      flash.now[:notice] = "Email or password is incorrect."
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    reset_session
    redirect_to login_path, status: :see_other
  end
end
