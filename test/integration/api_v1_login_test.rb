require "test_helper"

# ログイン API のテスト。
class ApiV1LoginTest < ActionDispatch::IntegrationTest
  # 正しいメールアドレスとパスワードで、アクセストークンを返すことを確かめる。
  #
  # 戻り値:: なし
  test "ログインするとアクセストークンを返す" do
    alice = users(:alice)

    post "/api/v1/login", params: { email: "alice@example.com", password: "password" }

    assert_response :success
    assert_equal(
      { "email" => "alice@example.com", "token_type" => "Bearer", "user_id" => alice.id,
        "access_token" => alice.access_token },
      response.parsed_body
    )
  end

  # メールアドレスの大文字と小文字を区別しないことを確かめる。
  #
  # 戻り値:: なし
  test "メールアドレスは大文字でもログインできる" do
    post "/api/v1/login", params: { email: "ALICE@example.com", password: "password" }

    assert_response :success
  end

  # ログインするとサインイン回数などが記録されることを確かめる。
  #
  # 戻り値:: なし
  test "ログインするとサインインの記録が残る" do
    assert_changes -> { users(:alice).reload.sign_in_count }, from: 0, to: 1 do
      post "/api/v1/login", params: { email: "alice@example.com", password: "password" }
    end
  end

  # 登録されていないメールアドレスでは 401 を返すことを確かめる。
  #
  # 戻り値:: なし
  test "登録されていないメールアドレスでは 401 を返す" do
    post "/api/v1/login", params: { email: "nobody@example.com", password: "password" }

    assert_response :unauthorized
    assert_equal({ "error" => "Invalid email." }, response.parsed_body)
  end

  # パスワードが違うと 401 を返すことを確かめる。
  #
  # 戻り値:: なし
  test "パスワードが違うと 401 を返す" do
    post "/api/v1/login", params: { email: "alice@example.com", password: "wrong-password" }

    assert_response :unauthorized
    assert_equal({ "error" => "Invalid password." }, response.parsed_body)
  end
end
