# Demo records use synthetic names, contact details, and claim evidence.

central = Zone.find_or_create_by!(name: "Central Campus")
front_hill = Zone.find_or_create_by!(name: "Front Hill")
top_of_hill = Zone.find_or_create_by!(name: "Top of the Hill")
rear_hill = Zone.find_or_create_by!(name: "Rear Hill")

library = Facility.find_or_initialize_by(slug: "university-library")
library.update!(zone: central, name: "University Library")

sports = Facility.find_or_initialize_by(slug: "university-sports-centre")
sports.update!(zone: front_hill, name: "University Sports Centre")

new_asia = Facility.find_or_initialize_by(slug: "new-asia-college")
new_asia.update!(zone: top_of_hill, name: "New Asia College")

shaw = Facility.find_or_initialize_by(slug: "shaw-college")
shaw.update!(zone: rear_hill, name: "Shaw College")

seed_user = lambda do |email, legacy_email:, name:, role:, facility:, password:|
  user = User.find_by(email:) || User.find_by(email: legacy_email) || User.new
  user.update!(
    email:, name:, role:, facility:,
    password:, password_confirmation: password
  )
  user
end

alice = seed_user.call(
  "alice@student.cuhk.edu.hk", legacy_email: "alex.chan@student.cuhk.edu.hk",
  name: "Alice Chan", role: "user", facility: nil, password: "demo1234"
)
bella = seed_user.call(
  "bella@student.cuhk.edu.hk", legacy_email: "morgan.lee@student.cuhk.edu.hk",
  name: "Bella Lee", role: "user", facility: nil, password: "demo1234"
)

library_staff = seed_user.call(
  "library@staff.cuhk.edu.hk", legacy_email: "staff1@staff.cuhk.edu.hk",
  name: "Library Staff", role: "staff", facility: library, password: "staff1234"
)
sports_staff = seed_user.call(
  "sports@staff.cuhk.edu.hk", legacy_email: "staff2@staff.cuhk.edu.hk",
  name: "Sports Staff", role: "staff", facility: sports, password: "staff1234"
)
new_asia_staff = seed_user.call(
  "newasia@staff.cuhk.edu.hk", legacy_email: "staff3@staff.cuhk.edu.hk",
  name: "New Asia Staff", role: "staff", facility: new_asia, password: "staff1234"
)
seed_user.call(
  "shaw@staff.cuhk.edu.hk", legacy_email: "staff4@staff.cuhk.edu.hk",
  name: "Shaw Staff", role: "staff", facility: shaw, password: "staff1234"
)

# Remove the superseded seed record from the earlier two-zone demo data.
Item.where(reference_code: "DEMO-SHAW-001").find_each(&:destroy!)

items = [
  [ "DEMO-LIB-001", library, "Black wireless headphones", "Electronics", 2.days.ago, "available" ],
  [ "DEMO-LIB-002", library, "Navy canvas tote bag", "Bags & wallets", 5.days.ago, "available" ],
  [ "DEMO-LIB-003", library, "Blue scarf", "Clothing", 4.days.ago, "available" ],
  [ "DEMO-SPORT-001", sports, "Badminton racket", "Sports equipment", 1.day.ago, "available" ],
  [ "DEMO-SPORT-002", sports, "Red water bottle", "Other", 8.days.ago, "available" ],
  [ "DEMO-TOP-001", new_asia, "Student notebook", "Books & stationery", 4.days.ago, "available" ],
  [ "DEMO-TOP-002", new_asia, "Blue cap", "Clothing", 10.days.ago, "claim_pending" ],
  [ "DEMO-TOP-003", new_asia, "Black wallet", "Bags & wallets", 12.days.ago, "collected" ],
  [ "DEMO-REAR-001", shaw, "Silver key ring", "Keys", 3.days.ago, "available" ],
  [ "DEMO-REAR-002", shaw, "Octopus card", "Cards", 6.days.ago, "available" ],
  [ "DEMO-REAR-003", shaw, "Folding umbrella", "Other", 80.days.ago, "expired" ]
]

items.each do |_legacy_reference, facility, title, category, found_at, status|
  item = Item.find_or_initialize_by(facility:, title:)
  item.update!(
    facility:, title:, category:, found_at:,
    expires_at: found_at + 60.days, status:,
    collected_at: status == "collected" ? 1.day.ago : nil
  )
end

library_item = Item.find_by!(facility: library, title: "Black wireless headphones")
contested_item = Item.find_by!(facility: sports, title: "Red water bottle")

[
  [ library_item, bella, "A small white paint mark on the left hinge." ],
  [ contested_item, alice, "The geometric sticker has an orange triangle." ],
  [ contested_item, bella, "The bottle cap is dark blue." ]
].each do |item, user, evidence|
  claim = Claim.find_or_initialize_by(item:, user:)
  claim.update!(
    contact_information: user.email,
    ownership_evidence: evidence,
    status: "pending", reviewer: nil, reviewed_at: nil, collected_at: nil,
    created_at: 2.hours.ago
  )
  item.update!(status: "claim_pending")
end

approved_item = Item.find_by!(facility: new_asia, title: "Blue cap")
approved_claim = Claim.find_or_initialize_by(item: approved_item, user: bella)
approved_claim.created_at ||= 1.day.ago
approved_claim.update!(
  contact_information: bella.email,
  ownership_evidence: "There is a small white logo on the side.",
  status: "approved", reviewer: new_asia_staff,
  created_at: 1.day.ago, reviewed_at: 3.hours.ago, collected_at: nil
)

collected_item = Item.find_by!(facility: new_asia, title: "Black wallet")
collected_claim = Claim.find_or_initialize_by(item: collected_item, user: alice)
collected_claim.update!(
  contact_information: alice.email,
  ownership_evidence: "There is a small blue mark inside.",
  status: "collected", reviewer: new_asia_staff,
  created_at: 2.days.ago, reviewed_at: 1.day.ago, collected_at: 3.hours.ago
)
collected_item.update!(status: "collected", collected_at: collected_claim.collected_at)

Item.where.not(reference_code: nil).find_each do |item|
  next if item.reference_code.match?(/\ALF-\d{6}\z/)

  item.update_columns(reference_code: "TMP-#{item.id}")
end

Item.where("reference_code LIKE 'TMP-%'").find_each do |item|
  item.update_columns(
    reference_code: loop do
      candidate = format("LF-%06d", SecureRandom.random_number(1_000_000))
      break candidate unless Item.exists?(reference_code: candidate)
    end
  )
end

Item.includes(:claims).find_each do |item|
  next if item.collected? || item.expired?

  status = item.claims.where(status: %w[pending approved]).exists? ? "claim_pending" : "available"
  item.update_columns(status:) unless item.status == status
end

puts "Seeded 4 zones, 4 facilities, 6 users, 11 items, and 5 claims."
puts "Student: alice@student.cuhk.edu.hk / demo1234"
puts "Staff: library@staff.cuhk.edu.hk / staff1234"
