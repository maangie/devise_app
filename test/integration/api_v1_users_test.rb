require "test_helper"

# ユーザの登録とユーザ情報の取得 API のテスト。
class ApiV1UsersTest < ActionDispatch::IntegrationTest
  # 登録に成功すると、アクセストークンを返すことを確かめる。
  #
  # 戻り値:: なし
  test "ユーザを登録するとアクセストークンを返す" do
    assert_difference -> { User.count }, 1 do
      post "/api/v1/users", params: { user: { email: "carol@example.com", password: "password" } }
    end

    assert_response :success
    user = User.find_by!(email: "carol@example.com")
    assert_equal(
      { "email" => "carol@example.com", "token_type" => "Bearer", "user_id" => user.id,
        "access_token" => user.access_token },
      response.parsed_body
    )
  end

  # 不正な値では登録できず、422 を返すことを確かめる。
  #
  # 戻り値:: なし
  test "不正なメールアドレスや短いパスワードでは 422 を返す" do
    assert_no_difference -> { User.count } do
      post "/api/v1/users", params: { user: { email: "not-an-email", password: "123" } }
    end

    assert_response :unprocessable_content
    assert_equal "Could not create the user.", response.parsed_body["error"]
    assert_not_empty response.parsed_body["details"]
  end

  # 登録済みのメールアドレスでは登録できないことを確かめる。
  #
  # 戻り値:: なし
  test "登録済みのメールアドレスでは 422 を返す" do
    assert_no_difference -> { User.count } do
      post "/api/v1/users", params: { user: { email: "alice@example.com", password: "password" } }
    end

    assert_response :unprocessable_content
  end

  # 正しいアクセストークンで、ログイン中のユーザの情報を返すことを確かめる。
  #
  # 戻り値:: なし
  test "アクセストークンでユーザ情報を取得できる" do
    alice = users(:alice)

    get "/api/v1/users/#{alice.id}", headers: { "Authorization" => alice.access_token }

    assert_response :success
    body = response.parsed_body
    assert_equal alice.id, body["id"]
    assert_equal "alice@example.com", body["email"]
    assert_equal alice.access_token, body["access_token"]
    assert_not body.key?("encrypted_password"), "パスワードのハッシュは返さない"
  end

  # アクセストークンが無いか正しくなければ 401 を返すことを確かめる。
  #
  # 戻り値:: なし
  test "アクセストークンが無いか正しくなければ 401 を返す" do
    alice = users(:alice)

    [ nil, "1:wrong-token", "no-colon-token", "999:alice-access-token", users(:bob).access_token.sub("2:", "1:") ]
      .each do |token|
        headers = token ? { "Authorization" => token } : {}
        get "/api/v1/users/#{alice.id}", headers: headers

        assert_response :unauthorized, token.inspect
        assert_equal "Invalid or missing access token.", response.parsed_body["error"]
      end
  end
end
