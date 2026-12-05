require "test_helper"

# User モデルのテスト。
class UserTest < ActiveSupport::TestCase
  # 作成時に "ユーザID:ランダム文字列" 形式のアクセストークンが発行されることを確かめる。
  #
  # 戻り値:: なし
  test "作成時にアクセストークンを発行する" do
    user = User.create!(email: "new@example.com", password: "password")

    assert_match(/\A#{user.id}:\S+\z/, user.reload.access_token)
  end

  # 発行し直すとアクセストークンが変わることを確かめる。
  #
  # 戻り値:: なし
  test "アクセストークンを発行し直せる" do
    user = users(:alice)

    assert_changes -> { user.reload.access_token } do
      user.update_access_token!
    end
    assert user.access_token.start_with?("#{user.id}:")
  end

  # メールアドレスが無いと保存できないことを確かめる。
  #
  # 戻り値:: なし
  test "メールアドレスは必須" do
    user = User.new(password: "password")

    assert_not user.valid?
    assert user.errors.of_kind?(:email, :blank)
  end
end
