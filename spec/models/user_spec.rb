require "rails_helper"

RSpec.describe User do
  it "normalises a valid CUHK email" do
    user = build(:user, email: "  Student@Student.CUHK.EDU.HK ")
    expect(user).to be_valid
    user.valid?
    expect(user.email).to eq("student@student.cuhk.edu.hk")
  end

  it "rejects non-CUHK email addresses" do
    user = build(:user, email: "student@example.com")
    expect(user).not_to be_valid
    expect(user.errors[:email]).to include("must be a valid CUHK email address")
  end

  it "requires staff accounts to belong to a facility" do
    user = build(:user, role: "staff", facility: nil)
    expect(user).not_to be_valid
    expect(user.errors[:facility]).to include("is required for facility staff")
  end

  it "prevents regular accounts from belonging to a facility" do
    user = build(:user, facility: create(:facility))
    expect(user).not_to be_valid
    expect(user.errors[:facility]).to include("is only available to staff accounts")
  end

  it "authenticates with a valid password" do
    user = create(:user)
    expect(user.authenticate("DemoPass123!")).to eq(user)
    expect(user.authenticate("wrong-password")).to be(false)
  end
end
