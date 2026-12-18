require "test_helper"

class MypagesControllerTest < ActionDispatch::IntegrationTest
  test "guests must sign in" do
    get mypage_path
    assert_redirected_to new_user_session_path
  end

  test "signing up saves the name and displays the new profile" do
    assert_difference "User.count", 1 do
      post user_registration_path, params: {
        user: { name: "花子", email: "hanako@example.com", password: "password", password_confirmation: "password" }
      }
    end
    assert_redirected_to mypage_path
    follow_redirect!
    assert_response :success
    assert_select "td", text: "花子"
    assert_select "td", text: "hanako@example.com"
  end

  test "signing in displays the user's profile and signing out protects it again" do
    user = users(:taro)
    post user_session_path, params: { user: { email: user.email, password: "password" } }
    assert_redirected_to mypage_path
    follow_redirect!
    assert_select "td", text: user.name
    assert_select "td", text: user.email

    delete destroy_user_session_path
    assert_redirected_to root_path
    get mypage_path
    assert_redirected_to new_user_session_path
  end

  test "users can edit their name" do
    user = users(:taro)
    post user_session_path, params: { user: { email: user.email, password: "password" } }
    get edit_user_registration_path
    assert_select "input[name='user[name]'][value=?]", user.name

    patch user_registration_path, params: { user: { name: "次郎", current_password: "password" } }
    assert_equal "次郎", user.reload.name
  end

  test "invalid credentials display an error" do
    post user_session_path, params: { user: { email: users(:taro).email, password: "wrong" } }
    assert_response :unprocessable_content
    assert_select "[role=alert]", /\S/
  end
end
