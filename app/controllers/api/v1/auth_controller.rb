module Api
  module V1
    class AuthController < BaseController
      skip_before_action :authenticate_user!

      # POST /api/v1/auth/register
      def register
        if User.count > 0
          return render_conflict("Registration is closed. Only one user is allowed.")
        end

        user = User.new(register_params)
        if user.save
          render_created({ id: user.id, email: user.email, name: user.name })
        else
          render_validation_error(user.errors)
        end
      end

      # POST /api/v1/auth/login
      def login
        user = User.find_by(email: login_params[:email])

        if user&.authenticate(login_params[:password])
          token = JwtService.encode({ user_id: user.id })
          render_success({ token: token, user: { id: user.id, email: user.email, name: user.name } })
        else
          render_unauthorized("Invalid email or password")
        end
      end

      private

      def register_params
        params.require(:auth).permit(:email, :password, :name)
      end

      def login_params
        params.require(:auth).permit(:email, :password)
      end
    end
  end
end
