require "rails_helper"

RSpec.describe "Items", type: :request do
  let(:zone) { create(:zone, name: "Central Campus") }
  let(:facility) { create(:facility, zone:, name: "University Library") }
  let!(:item) do
    create(:item, facility:, title: "Black Headphones", category: "Electronics")
  end

  def count_sql_queries
    count = 0
    callback = lambda do |_name, _started, _finished, _unique_id, payload|
      next if payload[:cached] || %w[SCHEMA TRANSACTION].include?(payload[:name])

      count += 1
    end

    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") { yield }
    count
  end

  it "shows public inventory fields without private claim information" do
    create(:claim, item:, contact_information: "private@student.cuhk.edu.hk",
           ownership_evidence: "PRIVATE OWNERSHIP MARK")
    item.update!(status: "claim_pending")
    create(:item, facility:, status: "collected")
    create(:item, facility:, found_at: 70.days.ago, expires_at: 1.day.ago)

    get items_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Black Headphones", "University Library", "Central Campus")
    expect(response.body).to include("Claim pending")
    expect(response.body).not_to include("private@student.cuhk.edu.hk", "PRIVATE OWNERSHIP MARK")
    expect(response.body).not_to include("Collected")
  end

  it "renders item cards without per-item claim queries" do
    5.times do |index|
      additional_item = create(:item, facility:, title: "Found item #{index}")
      create(:claim, item: additional_item) if index.even?
    end

    query_count = count_sql_queries { get items_path }

    expect(response).to have_http_status(:ok)
    expect(query_count).to be <= 12
  end

  it "searches and filters public listings" do
    other = create(:item, facility:, title: "Blue Bottle", category: "Other")

    get items_path, params: { q: "Headphones", category: "Electronics", facility_id: facility.id }
    expect(response.body).to include("Black Headphones")
    expect(response.body).not_to include("Blue Bottle")

    get items_path, params: { q: "Central" }
    expect(response.body).to include("Black Headphones", "Blue Bottle")
    expect(other).to be_present
  end

  it "returns 404 for a listing that is no longer available" do
    item.update!(status: "collected")
    get item_path(item)
    expect(response).to have_http_status(:not_found)
  end
end
