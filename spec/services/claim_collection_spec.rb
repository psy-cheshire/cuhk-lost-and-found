require "rails_helper"

RSpec.describe ClaimCollection do
  let(:facility) { create(:facility) }
  let(:reviewer) { create(:staff_user, facility:) }
  let(:item) { create(:item, facility:, status: "claim_pending") }
  let(:claim) do
    create(
      :claim, item:, reviewer:, status: "approved", reviewed_at: 1.hour.ago
    )
  end

  it "records collection on both the approved claim and its item" do
    described_class.new(claim:, reviewer:).call

    expect(claim.reload).to be_collected
    expect(claim.collected_at).to be_present
    expect(item.reload).to be_collected
    expect(item.collected_at).to be_present
  end

  it "rejects a claim that has not been approved" do
    claim.update!(status: "pending", reviewer: nil, reviewed_at: nil)

    expect do
      described_class.new(claim:, reviewer:).call
    end.to raise_error(described_class::Error, /Only an approved claim/)
  end

  it "rejects staff from another facility" do
    expect do
      described_class.new(claim:, reviewer: create(:staff_user)).call
    end.to raise_error(described_class::Error, /another facility/)
  end

  it "repairs a legacy approved claim when its item is already collected" do
    item.update!(status: "collected", collected_at: 2.days.ago)
    claim.update_columns(collected_at: nil)

    described_class.new(claim:, reviewer:).call

    expect(claim.reload).to be_collected
    expect(claim.collected_at).to be_present
  end
end
