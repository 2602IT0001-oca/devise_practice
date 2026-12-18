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
    assert_text "サインアップが完了しました。ログイン中です。"
    assert_text "花子"
    click_link "プロフィールを編集"
    fill_in "名前", with: "春子"
    fill_in "現在のパスワード", with: "password"
    click_button "更新する"

    assert_current_path root_path
    assert_no_link "ログイン"
    assert_no_link "サインアップ"
    click_link "マイページ"
    assert_text "春子"

    click_button "ログアウト"
    assert_current_path root_path
    assert_link "ログイン"
  end

  test "registration shows errors and allows a corrected submission" do
    visit new_user_registration_path
    fill_in "メールアドレス", with: users(:taro).email
    fill_in "パスワード", with: "short", exact: true
    fill_in "パスワードの確認", with: "wrong"
    assert_no_difference "User.count" do
      click_button "サインアップ"
    end

    within "[role=alert]" do
      assert_text "サインアップできませんでした"
      assert_text "メールアドレスは登録済みです"
      assert_text "名前を入力してください"
      assert_text "パスワードは6文字以上"
      assert_text "パスワードの確認が一致しません"
    end

    fill_in "名前", with: "次郎"
    fill_in "メールアドレス", with: "jiro@example.com"
    fill_in "パスワード", with: "password", exact: true
    fill_in "パスワードの確認", with: "password"
    click_button "サインアップ"
    assert_current_path mypage_path
    assert_text "次郎"
  end
end
