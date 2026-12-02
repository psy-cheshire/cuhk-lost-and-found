require "rails_helper"

RSpec.describe Item do
  it "defaults the reference and 60-day expiry" do
    found_at = Time.zone.local(2026, 11, 1, 10)
    item = build(:item, reference_code: nil, found_at: found_at, expires_at: nil)
    item.valid?

    expect(item.reference_code).to match(/\ALF-\d{6}\z/)
    expect(item.expires_at).to eq(found_at + 60.days)
  end

  it "rejects an expiry that is not after the found time" do
    item = build(:item, found_at: Time.current, expires_at: 1.minute.ago)
    expect(item).not_to be_valid
    expect(item.errors[:expires_at]).to include("must be after the found date")
  end

  it "rejects a future found date" do
    item = build(:item, found_at: 1.day.from_now, expires_at: 61.days.from_now)
    expect(item).not_to be_valid
    expect(item.errors[:found_at]).to include("cannot be in the future")
  end

  it "finds available items and excludes expired records" do
    available = create(:item)
    create(:item, status: "expired")
    create(:item, found_at: 70.days.ago, expires_at: 10.days.ago)

    expect(described_class.available_now).to contain_exactly(available)
  end

  it "keeps items with pending claims open for additional claimants" do
    available = create(:item)
    pending = create(:item, status: "claim_pending")
    create(:item, status: "collected")
    create(:item, status: "expired")

    expect(described_class.open_for_claims).to contain_exactly(available, pending)
  end

  it "derives a clear review status from its claims" do
    reviewed_item = create(:item)
    create(:claim, item: reviewed_item)

    expect(reviewed_item.display_status).to eq("claim_pending")
  end

  it "becomes read-only after a claim is approved" do
    reviewed_item = create(:item, status: "claim_pending")
    reviewer = create(:staff_user, facility: reviewed_item.facility)
    create(:claim, item: reviewed_item, reviewer:, status: "approved", reviewed_at: 1.hour.ago)

    expect(reviewed_item.editable?).to be(false)
  end

  it "marks due records as expired" do
    due = create(:item, found_at: 70.days.ago, expires_at: 1.day.ago)
    described_class.expire_due!
    expect(due.reload.status).to eq("expired")
  end

  it "searches titles, categories, facilities, and zones" do
    zone = create(:zone, name: "Top Hill")
    facility = create(:facility, zone:, name: "Science Library")
    match = create(:item, facility:, title: "Blue Umbrella", category: "Other")
    create(:item, title: "Other object")

    expect(described_class.matching("Top Hill")).to contain_exactly(match)
    expect(described_class.matching("Science")).to contain_exactly(match)
    expect(described_class.matching("Umbrella")).to contain_exactly(match)
    expect(described_class.matching("").count).to eq(2)
  end
end
