module Api
  module V1
    # ログインやユーザ登録のときに返す、アクセストークンの JSON を組み立てる。
    class SessionSerializer < ActiveModel::Serializer
      attributes :email, :token_type, :user_id, :access_token

      # ユーザ ID を返す。
      #
      # 戻り値:: ユーザ ID
      def user_id
        object.id
      end

      # トークンの種類を返す。
      #
      # 戻り値:: 常に "Bearer"
      def token_type
        "Bearer"
      end
    end
  end
end
