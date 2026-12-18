require "test_helper"

class RegistrationTest < ActionDispatch::SystemTestCase
  driven_by :rack_test

  test "a visitor signs up from the home page and logs out" do
    visit root_path
    click_link "サインアップ"
    fill_in "名前", with: "花子"
    fill_in "メールアドレス", with: "hanako@example.com"
    fill_in "パスワード", with: "password", exact: true
    fill_in "パスワードの確認", with: "password"
    click_button "サインアップ"

    assert_current_path mypage_path
    assert_text "花子"
    click_button "ログアウト"
    assert_current_path root_path
    assert_link "ログイン"
  end
end
