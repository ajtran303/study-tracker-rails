module Authenticatable
  extend ActiveSupport::Concern

  private

  def current_user
    @current_user
  end

  def authenticate_user!
    @current_user = authenticate_from_token || authenticate_from_session
    render_unauthorized unless @current_user
  end

  def authenticate_from_token
    header = request.headers["Authorization"]
    return nil unless header&.start_with?("Bearer ")

    token = header.split(" ").last
    payload = JwtService.decode(token)
    return nil unless payload

    User.find_by(id: payload["user_id"])
  rescue
    nil
  end

  def authenticate_from_session
    return nil unless session[:user_id]
    User.find_by(id: session[:user_id])
  end
end
