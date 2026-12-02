require "rails_helper"

RSpec.describe "Claims", type: :request do
  let(:user) { create(:user) }
  let(:item) { create(:item) }

  def sign_in(candidate = user)
    post session_path, params: { email: candidate.email, password: "DemoPass123!" }
  end

  it "requires sign in before submitting a claim" do
    get new_item_claim_path(item)
    expect(response).to redirect_to(new_session_path)
  end

  it "submits a claim from the item workflow" do
    sign_in

    expect do
      post item_claims_path(item), params: {
        claim: {
          contact_information: "fictional-contact@student.cuhk.edu.hk",
          ownership_evidence: "Fictional scratch on the case"
        }
      }
    end.to change(Claim, :count).by(1)

    expect(response).to redirect_to(claim_path(Claim.last))
    expect(item.reload.status).to eq("claim_pending")
  end

  it "shows a validation error when claim contact is blank" do
    sign_in
    post item_claims_path(item), params: { claim: { contact_information: "" } }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("Contact information can&#39;t be blank")
  end

  it "shows only the signed-in user's claims" do
    own_claim = create(:claim, user:, item:, status: "pending")
    other_claim = create(:claim, item: create(:item), status: "pending")
    item.update!(status: "claim_pending")
    sign_in

    get claims_path
    expect(response.body).to include(item.title)
    expect(response.body).not_to include(other_claim.item.title)

    get claim_path(own_claim)
    expect(response).to have_http_status(:ok)
    get claim_path(other_claim)
    expect(response).to have_http_status(:not_found)
  end

  it "links an existing pending claim instead of showing the claim form again" do
    claim = create(:claim, user:, item:, status: "pending")
    item.update!(status: "claim_pending")
    sign_in

    get item_path(item)

    expect(response.body).to include("You already submitted a claim", "View my claim")
    expect(response.body).not_to include("Submit a claim")
    expect(claim).to be_pending
  end

  it "offers a rejected claim for updating" do
    reviewer = create(:staff_user, facility: item.facility)
    create(:claim, user:, item:, status: "rejected", reviewer:, reviewed_at: 1.hour.ago)
    sign_in

    get item_path(item)

    expect(response.body).to include("Your claim was rejected", "Update claim")
  end

  it "prevents staff accounts from using the claimant workflow" do
    sign_in(create(:staff_user))
    get claims_path

    expect(response).to redirect_to(root_path)
    expect(flash[:alert]).to include("Student accounts")
  end
end
