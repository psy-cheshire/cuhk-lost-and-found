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

[
  [ "Alex Chan", "alex.chan@student.cuhk.edu.hk" ],
  [ "Morgan Lee", "morgan.lee@student.cuhk.edu.hk" ]
].each do |name, email|
  user = User.find_or_initialize_by(email: email)
  user.update!(
    name:, role: "user", facility: nil, password: "DemoPass123!",
    password_confirmation: "DemoPass123!"
  )
end

[
  [ "Library Staff", "library.staff@library.cuhk.edu.hk", library ],
  [ "Sports Staff", "sports.staff@sports.cuhk.edu.hk", sports ],
  [ "New Asia Staff", "newasia.staff@newasia.cuhk.edu.hk", new_asia ],
  [ "Shaw Staff", "shaw.staff@shaw.cuhk.edu.hk", shaw ]
].each do |name, email, facility|
  user = User.find_or_initialize_by(email: email)
  user.update!(
    name:, role: "staff", facility:, password: "StaffPass123!",
    password_confirmation: "StaffPass123!"
  )
end

alex = User.find_by!(email: "alex.chan@student.cuhk.edu.hk")
morgan = User.find_by!(email: "morgan.lee@student.cuhk.edu.hk")

# Remove the superseded seed record from the earlier two-zone demo data.
Item.where(reference_code: "DEMO-SHAW-001").find_each(&:destroy!)

items = [
  [ "DEMO-LIB-001", library, "Black wireless headphones", "Electronics", 2.days.ago ],
  [ "DEMO-LIB-002", library, "Navy canvas tote bag", "Bags & wallets", 5.days.ago ],
  [ "DEMO-SPORT-001", sports, "Badminton racket", "Sports equipment", 1.day.ago ],
  [ "DEMO-SPORT-002", sports, "Red water bottle", "Other", 8.days.ago ],
  [ "DEMO-TOP-001", new_asia, "Student notebook", "Books & stationery", 4.days.ago ],
  [ "DEMO-REAR-001", shaw, "Silver key ring", "Keys", 3.days.ago ],
  [ "DEMO-REAR-002", shaw, "Octopus card", "Cards", 6.days.ago ]
]

items.each do |reference_code, facility, title, category, found_at|
  item = Item.find_or_initialize_by(reference_code:)
  item.update!(
    facility:, title:, category:, found_at:,
    expires_at: found_at + 60.days, status: "available",
    collected_at: nil
  )
end

library_item = Item.find_by!(reference_code: "DEMO-LIB-001")
contested_item = Item.find_by!(reference_code: "DEMO-SPORT-002")

[
  [ library_item, morgan, "A small white paint mark on the left hinge." ],
  [ contested_item, alex, "The geometric sticker has an orange triangle." ],
  [ contested_item, morgan, "The bottle cap is dark blue." ]
].each do |item, user, evidence|
  claim = Claim.find_or_initialize_by(item:, user:)
  claim.update!(
    contact_information: user.email,
    ownership_evidence: evidence,
    status: "pending", reviewer: nil, reviewed_at: nil, collected_at: nil
  )
  item.update!(status: "claim_pending")
end

puts "Seeded 4 zones, 4 facilities, 6 users, 7 items, and 3 claims."
puts "Student: alex.chan@student.cuhk.edu.hk / DemoPass123!"
puts "Staff: library.staff@library.cuhk.edu.hk / StaffPass123!"
