require "rails_helper"

RSpec.describe ApplicationHelper, type: :helper do
  it "renders friendly labels for item and claim statuses" do
    expect(helper.status_badge("claim_pending")).to include("Claim pending")
    expect(helper.status_badge("approved")).to include("Approved")
  end

  it "sets a descriptive page title" do
    helper.page_title("Browse items")
    expect(helper.view_flow.get(:title)).to eq("Browse items | CUHK Lost &amp; Found")
  end
end
