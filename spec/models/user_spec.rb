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

  it "requires student and staff accounts to use their respective subdomains" do
    student = build(:user, email: "wrong@staff.cuhk.edu.hk")
    staff = build(:staff_user, email: "wrong@facility.cuhk.edu.hk")

    expect(student).not_to be_valid
    expect(student.errors[:email]).to include("must use @student.cuhk.edu.hk for this account type")
    expect(staff).not_to be_valid
    expect(staff.errors[:email]).to include("must use @staff.cuhk.edu.hk for this account type")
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
