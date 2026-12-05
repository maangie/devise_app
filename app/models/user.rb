# API を使うユーザ。
# 作成時に "ユーザID:ランダム文字列" 形式のアクセストークンを発行する。
class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable

  after_create :update_access_token!

  validates :email, presence: true

  # アクセストークンを発行し直して保存する。
  #
  # 戻り値:: 保存できたら true
  def update_access_token!
    self.access_token = "#{id}:#{Devise.friendly_token}"
    save
  end
end
