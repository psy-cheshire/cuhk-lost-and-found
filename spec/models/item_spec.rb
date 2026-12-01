require "rails_helper"

RSpec.describe Item do
  it "defaults the reference and 60-day expiry" do
    found_at = Time.zone.local(2026, 11, 1, 10)
    item = build(:item, reference_code: nil, found_at: found_at, expires_at: nil)
    item.valid?

    expect(item.reference_code).to start_with("LF-")
    expect(item.expires_at).to eq(found_at + 60.days)
  end

  it "rejects an expiry that is not after the found time" do
    item = build(:item, found_at: Time.current, expires_at: 1.minute.ago)
    expect(item).not_to be_valid
    expect(item.errors[:expires_at]).to include("must be after the found date")
  end

  it "finds available items and excludes expired records" do
    available = create(:item)
    create(:item, status: "expired")
    create(:item, found_at: 70.days.ago, expires_at: 10.days.ago)

    expect(described_class.available_now).to contain_exactly(available)
  end

  it "marks due records as expired" do
    due = create(:item, found_at: 70.days.ago, expires_at: 1.day.ago)
    described_class.expire_due!
    expect(due.reload.status).to eq("expired")
  end

  it "searches titles, categories, facilities, and zones without matching private descriptions" do
    zone = create(:zone, name: "Top Hill")
    facility = create(:facility, zone:, name: "Science Library")
    match = create(:item, facility:, title: "Blue Umbrella", category: "Personal items",
                   description: "private compass clue")
    create(:item, title: "Other object", description: "Blue private clue")

    expect(described_class.matching("Top Hill")).to contain_exactly(match)
    expect(described_class.matching("Science")).to contain_exactly(match)
    expect(described_class.matching("Umbrella")).to contain_exactly(match)
    expect(described_class.matching("compass")).to be_empty
    expect(described_class.matching("").count).to eq(2)
  end
end
