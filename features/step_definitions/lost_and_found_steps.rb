Given("the {string} zone exists") do |zone_name|
  @zones ||= {}
  @zones[zone_name] = Zone.find_or_create_by!(name: zone_name)
end

Given("the {string} facility exists in {string}") do |facility_name, zone_name|
  @facilities ||= {}
  @facilities[facility_name] = Facility.find_or_create_by!(name: facility_name) do |facility|
    facility.zone = @zones.fetch(zone_name)
  end
end

Given("a student account named {string}") do |name|
  @accounts ||= {}
  email = "#{name.downcase.tr(' ', '.')}@student.cuhk.edu.hk"
  @accounts[name] = User.create!(
    name:, email:, role: "user", password: "DemoPass123!",
    password_confirmation: "DemoPass123!"
  )
end

Given("a staff account named {string} at {string}") do |name, facility_name|
  @accounts ||= {}
  email = "#{name.downcase.tr(' ', '.')}@staff.cuhk.edu.hk"
  @accounts[name] = User.create!(
    name:, email:, role: "staff", facility: @facilities.fetch(facility_name),
    password: "DemoPass123!", password_confirmation: "DemoPass123!"
  )
end

Given("a found item {string} at {string}") do |title, facility_name|
  @items ||= {}
  @items[title] = Item.create!(
    facility: @facilities.fetch(facility_name),
    title:, category: "Electronics",
    found_at: 2.days.ago, expires_at: 58.days.from_now
  )
end

Given("a claim by {string} for {string}") do |account_name, item_title|
  item = @items.fetch(item_title)
  Claim.create!(
    item:, user: @accounts.fetch(account_name),
    contact_information: @accounts.fetch(account_name).email,
    ownership_evidence: "A distinguishing ownership detail"
  )
  item.update!(status: "claim_pending")
end

When("I sign in as {string}") do |account_name|
  account = @accounts.fetch(account_name)
  visit new_session_path
  fill_in "CUHK email", with: account.email
  fill_in "Password", with: "DemoPass123!"
  click_button "Sign in"
end

When("I sign out") do
  click_button "Sign out"
end

When("I open the listing for {string}") do |item_title|
  visit item_path(@items.fetch(item_title))
end

When("I submit a claim with contact {string} and evidence {string}") do |contact, evidence|
  click_link "Submit a claim"
  fill_in "Contact information", with: contact
  fill_in "Ownership evidence", with: evidence
  click_button "Submit private claim"
  @latest_claim = Claim.order(:created_at).last
end

When("I open the pending claim for {string}") do |item_title|
  @latest_claim = @items.fetch(item_title).claims.pending.first
  visit staff_claim_path(@latest_claim)
end

When("I approve the claim") do
  click_button "Approve claim"
end

When("I mark the approved claim collected") do
  click_button "Mark collected"
end

When("I try to open the staff claim for {string}") do |item_title|
  claim = @items.fetch(item_title).claims.first
  visit staff_claim_path(claim)
end

Then("I should see the claim is pending review") do
  expect(page).to have_content("Under review")
  expect(@latest_claim.reload).to be_pending
end

Then("I should see the claim is approved") do
  expect(page).to have_content("Claim approved")
end

Then("I should see collection is recorded") do
  expect(page).to have_content("Collected")
end

Then("the item {string} should be collected") do |item_title|
  expect(@items.fetch(item_title).reload).to be_collected
end

Then("the claim should be approved") do
  expect(@latest_claim.reload).to be_approved
end

Then("the claim should be collected") do
  expect(@latest_claim.reload).to be_collected
end

Then("I should see a not found response") do
  expect(page.status_code).to eq(404)
  expect(page).to have_content("The page you were looking for doesn't exist")
end

Then("the claim for {string} should remain pending") do |item_title|
  expect(@items.fetch(item_title).claims.first).to be_pending
end

Then("all other claims for {string} should be rejected") do |item_title|
  claims = @items.fetch(item_title).claims
  expect(claims.approved.count).to eq(1)
  expect(claims.rejected.count).to eq(1)
end
