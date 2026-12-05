module Api
  module V1
    # メールアドレスとパスワードでログインし、アクセストークンを返すコントローラ。
    class SessionsController < ApplicationController
      skip_before_action :authenticate_user_from_token!

      # POST /api/v1/login
      # ログインに成功したらアクセストークンを返す。
      #
      # 戻り値:: なし
      def create
        @user = User.find_for_database_authentication(email: params[:email])
        return invalid_email unless @user

        if @user.valid_password?(params[:password])
          # API なのでセッションには保存しない
          sign_in :user, @user, store: false
          render json: @user, serializer: SessionSerializer, root: nil
        else
          invalid_password
        end
      end

      private

      # 登録されていないメールアドレスだったことを 401 で返す。
      #
      # 戻り値:: なし
      def invalid_email
        warden.custom_failure!
        render json: { error: t("invalid_email") }, status: :unauthorized
      end

      # パスワードが違ったことを 401 で返す。
      #
      # 戻り値:: なし
      def invalid_password
        warden.custom_failure!
        render json: { error: t("invalid_password") }, status: :unauthorized
      end
    end
  end
end
