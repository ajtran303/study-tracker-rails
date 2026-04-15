module ApiResponse
  extend ActiveSupport::Concern

  private

  def render_success(data, status: :ok)
    render json: { data: data, error: nil }, status: status
  end

  def render_created(data)
    render_success(data, status: :created)
  end

  def render_error(code:, message:, status:)
    render json: { data: nil, error: { code: code, message: message } }, status: status
  end

  def render_unauthorized(message = "Unauthorized")
    render_error(code: "UNAUTHORIZED", message: message, status: :unauthorized)
  end

  def render_not_found(message = "Not found")
    render_error(code: "NOT_FOUND", message: message, status: :not_found)
  end

  def render_conflict(message)
    render_error(code: "CONFLICT", message: message, status: :conflict)
  end

  def render_validation_error(errors)
    message = case errors
              when ActiveModel::Errors
                errors.full_messages.join(", ")
              when String
                errors
              else
                errors.to_s
              end
    render_error(code: "VALIDATION_ERROR", message: message, status: :unprocessable_entity)
  end

  def render_internal_error(message = "Internal server error")
    render_error(code: "INTERNAL_ERROR", message: message, status: :internal_server_error)
  end
end
