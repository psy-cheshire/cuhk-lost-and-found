require "rails_helper"

RSpec.describe "Staff workspace", type: :request do
  let(:facility) { create(:facility) }
  let(:staff) { create(:staff_user, facility:) }

  def sign_in(candidate = staff)
    post session_path, params: { email: candidate.email, password: "DemoPass123!" }
  end

  it "allows staff to add an item to their own facility" do
    sign_in
    found_date = Date.current - 1.day
    expect do
      post staff_items_path, params: {
        item: {
          title: "Blue Scarf",
          category: "Clothing",
          found_at: found_date
        }
      }
    end.to change(facility.items, :count).by(1)

    expect(response).to redirect_to(staff_item_path(facility.items.last))
    expect(facility.items.last.found_at.to_date).to eq(found_date)
  end

  it "shows validation errors for an invalid item" do
    sign_in
    post staff_items_path, params: {
      item: { title: "", category: "", found_at: "" }
    }
    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("Please correct")
  end

  it "renders the item form" do
    item = create(:item, facility:)
    sign_in

    get new_staff_item_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Found date")

    get edit_staff_item_path(item)
    expect(response).to have_http_status(:ok)
  end

  it "lets staff update an item in their facility" do
    item = create(:item, facility:)
    sign_in
    patch staff_item_path(item), params: {
      item: { title: "Updated title", category: "Books & stationery", found_at: item.found_at }
    }

    expect(response).to redirect_to(staff_item_path(item))
    expect(item.reload.title).to eq("Updated title")
  end

  it "does not let staff edit an approved item" do
    item = create(:item, facility:, status: "claim_pending")
    create(:claim, item:, reviewer: staff, status: "approved", reviewed_at: 1.hour.ago)
    sign_in

    get edit_staff_item_path(item)
    expect(response).to redirect_to(staff_item_path(item))

    patch staff_item_path(item), params: { item: { title: "Changed" } }
    expect(response).to redirect_to(staff_item_path(item))
    expect(item.reload.title).not_to eq("Changed")
  end

  it "returns 404 when staff request another facility's item by URL" do
    foreign_item = create(:item)
    sign_in
    get staff_item_path(foreign_item)

    expect(response).to have_http_status(:not_found)
  end

  it "shows only claims belonging to the staff member's facility" do
    own_claim = create(:claim, item: create(:item, facility:))
    foreign_claim = create(:claim)

    sign_in
    get staff_claims_path
    expect(response.body).to include(own_claim.item.title)
    expect(response.body).not_to include(foreign_claim.item.title)

    get staff_claim_path(foreign_claim)
    expect(response).to have_http_status(:not_found)
  end

  it "searches facility claims without exposing another facility" do
    own_claim = create(:claim, item: create(:item, facility:, title: "Blue Scarf"))
    foreign_claim = create(:claim, item: create(:item, title: "Blue Scarf"))
    sign_in

    get staff_claims_path, params: { q: "Scarf" }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(own_claim.item.reference_code)
    expect(response.body).not_to include(foreign_claim.item.reference_code)
  end

  it "approves a claim through the staff interface" do
    item = create(:item, facility:, status: "claim_pending")
    claim = create(:claim, item:)
    sign_in

    post approve_staff_claim_path(claim)

    expect(response).to redirect_to(staff_claim_path(claim))
    expect(claim.reload).to be_approved
    expect(item.reload).to be_claim_pending
  end

  it "records collection after a claim is approved" do
    item = create(:item, facility:, status: "claim_pending")
    claim = create(:claim, item:, reviewer: staff, status: "approved", reviewed_at: 1.hour.ago)
    sign_in

    post collect_staff_claim_path(claim)

    expect(response).to redirect_to(staff_claim_path(claim))
    expect(claim.reload).to be_collected
    expect(item.reload).to be_collected
  end

  it "rejects a claim and reopens the item when it is the last pending claim" do
    item = create(:item, facility:, status: "claim_pending")
    claim = create(:claim, item:)
    sign_in

    post reject_staff_claim_path(claim)

    expect(response).to redirect_to(staff_claim_path(claim))
    expect(claim.reload).to be_rejected
    expect(item.reload).to be_available
  end

  it "reports an approval failure without changing another facility" do
    item = create(:item, facility:, status: "collected")
    claim = create(:claim, item:)
    sign_in

    post approve_staff_claim_path(claim)

    expect(response).to redirect_to(staff_claim_path(claim))
    expect(flash[:alert]).to include("not awaiting")
  end

  it "denies a regular user access to the staff workspace" do
    sign_in(create(:user))
    get staff_root_path

    expect(response).to redirect_to(root_path)
    expect(flash[:alert]).to include("Facility staff access")
  end

  it "lists staff inventory and dashboard metrics" do
    create(:item, facility:)
    sign_in

    get staff_root_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Total item records")

    get staff_items_path, params: { status: "available", q: facility.name }
    expect(response).to have_http_status(:ok)
  end
end
