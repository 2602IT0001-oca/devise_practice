require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "name cannot be blank" do
    user = users(:taro)
    user.name = " "
    assert_not user.valid?
    assert user.errors.of_kind?(:name, :blank)
  end
end
