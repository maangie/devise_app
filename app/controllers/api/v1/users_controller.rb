module Api
  module V1
    # ユーザの登録と、ログイン中のユーザの情報を返すコントローラ。
    class UsersController < ApplicationController
      skip_before_action :authenticate_user_from_token!, only: [ :create ]

      # POST /api/v1/users
      # ユーザを登録し、アクセストークンを返す。
      # 登録できなければ 422 とエラーの内容を返す。
      #
      # 戻り値:: なし
      def create
        @user = User.new user_params

        if @user.save
          render json: @user, serializer: SessionSerializer, root: nil
        else
          render json: { error: t("user_create_error"), details: @user.errors.full_messages },
                 status: :unprocessable_content
        end
      end

      # GET /api/v1/users/:id
      # アクセストークンで認証したユーザの情報を返す。
      #
      # 戻り値:: なし
      def show
        render json: current_user
      end

      private

      # 登録に使ってよいパラメータを取り出す。
      #
      # 戻り値:: 許可したパラメータ
      def user_params
        params.expect(user: [ :email, :password ])
      end
    end
  end
end
