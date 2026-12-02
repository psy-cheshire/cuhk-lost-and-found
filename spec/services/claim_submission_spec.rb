require "rails_helper"

RSpec.describe ClaimSubmission do
  let(:item) { create(:item) }
  let(:user) { create(:user) }
  let(:attributes) do
    { contact_information: "test@student.cuhk.edu.hk", ownership_evidence: "fictional clue" }
  end

  it "creates a pending claim and moves the item to claim pending" do
    claim = described_class.new(item:, user:, attributes:).call

    expect(claim).to be_pending
    expect(item.reload.status).to eq("claim_pending")
  end

  it "rejects a staff account" do
    expect do
      described_class.new(item:, user: create(:staff_user), attributes:).call
    end.to raise_error(described_class::Error, /Only student and staff claimants/)
  end

  it "rejects duplicate claims from the same user" do
    create(:claim, item:, user:, status: "pending")
    item.update!(status: "claim_pending")

    expect do
      described_class.new(item:, user:, attributes:).call
    end.to raise_error(described_class::Error, /already submitted/)
  end

  it "marks and rejects an expired listing" do
    item.update!(found_at: 70.days.ago, expires_at: 1.day.ago)

    expect do
      described_class.new(item:, user:, attributes:).call
    end.to raise_error(described_class::Error, /no longer available/)
    expect(item.reload.status).to eq("expired")
  end

  it "accepts claims from multiple users while the item is pending review" do
    first_claim = described_class.new(item:, user:, attributes:).call
    second_user = create(:user)
    second_claim = described_class.new(item:, user: second_user, attributes:).call

    expect(first_claim).to be_pending
    expect(second_claim).to be_pending
    expect(item.reload).to be_claim_pending
  end

  it "reopens a rejected claim so the user can submit updated evidence" do
    reviewer = create(:staff_user, facility: item.facility)
    rejected = create(
      :claim, item:, user:, status: "rejected",
      reviewer:, reviewed_at: 1.hour.ago, ownership_evidence: "Old evidence"
    )
    updated_attributes = { contact_information: user.email, ownership_evidence: "New evidence" }

    claim = described_class.new(item:, user:, attributes: updated_attributes).call

    expect(claim.id).to eq(rejected.id)
    expect(claim).to be_pending
    expect(claim.ownership_evidence).to eq("New evidence")
    expect(claim.reviewer).to be_nil
    expect(item.reload).to be_claim_pending
  end
end
