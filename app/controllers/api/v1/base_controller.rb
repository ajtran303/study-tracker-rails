module Api
  module V1
    class BaseController < ActionController::API
      include ApiResponse
      include Authenticatable

      before_action :authenticate_user!

      rescue_from ActiveRecord::RecordNotFound do |e|
        render_not_found(e.message)
      end

      rescue_from ActiveRecord::RecordInvalid do |e|
        render_validation_error(e.record.errors)
      end

      rescue_from ActionController::ParameterMissing do |e|
        render_validation_error(e.message)
      end
    end
  end
end
