require "rails_helper"

RSpec.describe Claim do
  it "requires contact information" do
    claim = build(:claim, contact_information: nil)
    expect(claim).not_to be_valid
    expect(claim.errors[:contact_information]).to include("can't be blank")
  end

  it "allows only one claim by the same user for an item" do
    claim = create(:claim)
    duplicate = build(:claim, item: claim.item, user: claim.user)
    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:user_id]).to include("already submitted a claim for this item")
  end

  it "requires review metadata for a reviewed claim" do
    claim = build(:claim, status: "approved")
    expect(claim).not_to be_valid
    expect(claim.errors[:reviewer]).to be_present
    expect(claim.errors[:reviewed_at]).to be_present
  end

  it "does not allow review metadata on a pending claim" do
    claim = build(:claim, reviewed_at: Time.current)
    expect(claim).not_to be_valid
    expect(claim.errors[:reviewed_at]).to include("cannot be set while the claim is pending")
  end
end
