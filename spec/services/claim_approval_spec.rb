require "rails_helper"

RSpec.describe ClaimApproval do
  let(:facility) { create(:facility) }
  let(:reviewer) { create(:staff_user, facility:) }
  let(:item) { create(:item, facility:, status: "claim_pending") }
  let(:claimed_user) { create(:user) }
  let(:other_user) { create(:user) }
  let!(:claim) { create(:claim, item:, user: claimed_user) }
  let!(:other_claim) { create(:claim, item:, user: other_user) }

  it "records collection and rejects every other pending claim" do
    result = described_class.new(claim:, reviewer:).call

    expect(result).to be_approved
    expect(result.reviewed_at).to be_present
    expect(result.collected_at).to be_present
    expect(other_claim.reload).to be_rejected
    expect(other_claim.reviewer_id).to eq(reviewer.id)
    expect(item.reload).to be_collected
  end

  it "prevents the second approval after collection" do
    described_class.new(claim:, reviewer:).call

    expect do
      described_class.new(claim: other_claim.reload, reviewer:).call
    end.to raise_error(described_class::Error, /already been reviewed/)
  end

  it "prevents staff from another facility from approving" do
    other_reviewer = create(:staff_user)
    expect do
      described_class.new(claim:, reviewer: other_reviewer).call
    end.to raise_error(described_class::Error, /another facility/)
  end

  it "rejects a non-staff user" do
    expect do
      described_class.new(claim:, reviewer: claimed_user).call
    end.to raise_error(described_class::Error, /Only facility staff/)
  end
end
