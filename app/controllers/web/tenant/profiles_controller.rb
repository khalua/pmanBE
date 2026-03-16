class Web::Tenant::ProfilesController < WebController
  before_action :authenticate_user!
  before_action :require_tenant!

  def edit
    @user = current_user
  end

  def update
    @user = current_user

    if password_change_requested? && !current_user.authenticate(params[:current_password].to_s)
      flash.now[:alert] = "Current password is incorrect."
      render :edit, status: :unprocessable_entity
      return
    end

    if @user.update(profile_params)
      redirect_to edit_web_tenant_profile_path, notice: "Profile updated successfully."
    else
      flash.now[:alert] = @user.errors.full_messages.join(", ")
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def password_change_requested?
    params[:password].present?
  end

  def profile_params
    if password_change_requested?
      params.require(:user).permit(:name, :cell_phone, :email, :password, :password_confirmation)
    else
      params.require(:user).permit(:name, :cell_phone, :email)
    end
  end

  def require_tenant!
    redirect_to root_path, alert: "Not authorized." unless current_user&.tenant?
  end
end
