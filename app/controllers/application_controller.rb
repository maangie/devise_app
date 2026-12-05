# API 全体の基底コントローラ。
# Authorization ヘッダのアクセストークンでユーザを認証する。
class ApplicationController < ActionController::API
  include AbstractController::Translation

  before_action :authenticate_user_from_token!

  # Authorization ヘッダのアクセストークンでユーザを認証する。
  # トークンが無いか正しくなければ 401 を返す。
  #
  # 戻り値:: なし
  def authenticate_user_from_token!
    auth_token = request.headers["Authorization"]

    if auth_token
      authenticate_with_auth_token auth_token
    else
      authenticate_error
    end
  end

  private

  # アクセストークンを検証し、正しければそのユーザでサインインする。
  #
  # auth_token:: "ユーザID:ランダム文字列" 形式のアクセストークン
  # 戻り値:: なし
  def authenticate_with_auth_token(auth_token)
    return authenticate_error unless auth_token.include?(":")

    user_id = auth_token.split(":").first
    user = User.find_by(id: user_id)

    if user && Devise.secure_compare(user.access_token, auth_token)
      # API なのでセッションには保存しない
      sign_in user, store: false
    else
      authenticate_error
    end
  end

  # 認証に失敗したことを 401 で返す。
  #
  # 戻り値:: なし
  def authenticate_error
    render json: { error: t("unauthorized") }, status: :unauthorized
  end
end
