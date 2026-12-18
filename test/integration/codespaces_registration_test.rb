require "test_helper"

class CodespacesRegistrationTest < ActionDispatch::IntegrationTest
  setup do
    @previous_origin = Rails.configuration.x.codespaces_origin
    @previous_protection = ApplicationController.allow_forgery_protection
    ApplicationController.allow_forgery_protection = true
    Rails.configuration.x.codespaces_origin = "https://demo-3000.app.github.dev"
    https!
    host! "demo-3000.app.github.dev"
  end

  teardown do
    Rails.configuration.x.codespaces_origin = @previous_origin
    ApplicationController.allow_forgery_protection = @previous_protection
  end

  test "a forwarded form with a valid token signs up and reaches the profile" do
    register
    assert_redirected_to mypage_url
    follow_redirect!
    assert_response :success
    assert_select "td", text: "花子"
  end

  test "a forwarded form still requires a token" do
    assert_rejected { register(token: nil) }
  end

  test "a different origin is rejected even with a valid token" do
    assert_rejected { register(origin: "https://other.example.com") }
  end

  test "localhost is not trusted on other hosts" do
    host! "other-3000.app.github.dev"
    assert_rejected { register }
  end

  private

  def register(origin: "https://localhost:3000", token: form_token)
    post user_registration_path, headers: { "Origin" => origin }, params: {
      authenticity_token: token,
      user: { name: "花子", email: "hana@example.com", password: "password", password_confirmation: "password" }
    }
  end

  def form_token
    get new_user_registration_path
    assert_response :success
    css_select("input[name=authenticity_token]").first["value"]
  end

  def assert_rejected
    assert_no_difference "User.count" do
      yield
      assert_response :unprocessable_content
    end
  end
end
