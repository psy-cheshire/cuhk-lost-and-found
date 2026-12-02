require "rails_helper"

RSpec.describe ClaimRejection do
  let(:facility) { create(:facility) }
  let(:reviewer) { create(:staff_user, facility:) }
  let(:item) { create(:item, facility:, status: "claim_pending") }
  let(:claim) { create(:claim, item:) }

  it "rejects a claim and reopens the item when no claims remain pending" do
    described_class.new(claim:, reviewer:).call

    expect(claim.reload).to be_rejected
    expect(claim.reviewer).to eq(reviewer)
    expect(item.reload).to be_available
  end

  it "keeps the item claim pending when another claim is still pending" do
    create(:claim, item:)
    described_class.new(claim:, reviewer:).call

    expect(item.reload).to be_claim_pending
  end

  it "prevents staff from another facility from rejecting" do
    expect do
      described_class.new(claim:, reviewer: create(:staff_user)).call
    end.to raise_error(described_class::Error, /another facility/)
  end
end
