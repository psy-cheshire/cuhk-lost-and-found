# Synthetic demo data only. All names, contact details, and evidence are fictional.

front_hill = Zone.find_or_create_by!(name: "Front Hill")
central = Zone.find_or_create_by!(name: "Central Campus")

library = Facility.find_or_initialize_by(slug: "university-library")
library.assign_attributes(
  zone: central,
  name: "University Library",
  description: "Main campus library lost-property desk."
)
library.save!

sports = Facility.find_or_initialize_by(slug: "university-sports-centre")
sports.assign_attributes(
  zone: front_hill,
  name: "University Sports Centre",
  description: "Sports centre reception lost-property desk."
)
sports.save!

shaw = Facility.find_or_initialize_by(slug: "shaw-college")
shaw.assign_attributes(
  zone: central,
  name: "Shaw College",
  description: "College general office lost-property desk."
)
shaw.save!

students = [
  [ "Alex Chan", "alex.chan@student.cuhk.edu.hk" ],
  [ "Morgan Lee", "morgan.lee@student.cuhk.edu.hk" ]
]

students.each do |name, email|
  user = User.find_or_initialize_by(email: email)
  user.assign_attributes(
    name: name, role: "user", facility: nil, password: "DemoPass123!",
    password_confirmation: "DemoPass123!"
  )
  user.save!
end

staff_accounts = [
  [ "Library Staff", "library.staff@library.cuhk.edu.hk", library ],
  [ "Sports Staff", "sports.staff@sports.cuhk.edu.hk", sports ]
]

staff_accounts.each do |name, email, facility|
  user = User.find_or_initialize_by(email: email)
  user.assign_attributes(
    name: name, role: "staff", facility: facility, password: "StaffPass123!",
    password_confirmation: "StaffPass123!"
  )
  user.save!
end

alex = User.find_by!(email: "alex.chan@student.cuhk.edu.hk")
morgan = User.find_by!(email: "morgan.lee@student.cuhk.edu.hk")

item_specs = [
  {
    reference_code: "DEMO-LIB-001", facility: library,
    title: "Black wireless headphones", category: "Electronics",
    description: "Folding headphones found beside a reading desk; synthetic internal note.",
    found_at: 2.days.ago, status: "available"
  },
  {
    reference_code: "DEMO-LIB-002", facility: library,
    title: "Navy canvas tote bag", category: "Bags & wallets",
    description: "Canvas tote with a lighthouse button; synthetic internal note.",
    found_at: 5.days.ago, status: "available"
  },
  {
    reference_code: "DEMO-SPORT-001", facility: sports,
    title: "Badminton racket", category: "Sports equipment",
    description: "Blue grip racket left near court two.",
    found_at: 1.day.ago, status: "available"
  },
  {
    reference_code: "DEMO-SPORT-002", facility: sports,
    title: "Red water bottle", category: "Personal items",
    description: "Metal bottle with a geometric sticker.",
    found_at: 8.days.ago, status: "claim_pending"
  },
  {
    reference_code: "DEMO-SHAW-001", facility: shaw,
    title: "Silver key ring", category: "Keys & cards",
    description: "Key ring with three keys and a small green tag.",
    found_at: 3.days.ago, status: "available"
  }
]

item_specs.each do |spec|
  item = Item.find_or_initialize_by(reference_code: spec[:reference_code])
  item.assign_attributes(spec)
  item.expires_at = item.found_at + 60.days
  item.save!
end

contested_item = Item.find_by!(reference_code: "DEMO-SPORT-002")
library_item = Item.find_by!(reference_code: "DEMO-LIB-001")

claim = Claim.find_or_initialize_by(item: contested_item, user: alex)
claim.assign_attributes(
  contact_information: "alex.chan@student.cuhk.edu.hk (fictional)",
  ownership_evidence: "Fictional detail: geometric sticker has an orange triangle.",
  status: "pending", reviewer: nil, reviewed_at: nil, collected_at: nil
)
claim.save!

claim = Claim.find_or_initialize_by(item: contested_item, user: morgan)
claim.assign_attributes(
  contact_information: "morgan.lee@student.cuhk.edu.hk (fictional)",
  ownership_evidence: "Fictional detail: navy blue cap, not red.",
  status: "pending", reviewer: nil, reviewed_at: nil, collected_at: nil
)
claim.save!

claim = Claim.find_or_initialize_by(item: library_item, user: morgan)
claim.assign_attributes(
  contact_information: "morgan.lee@student.cuhk.edu.hk (fictional)",
  ownership_evidence: "Fictional detail: a tiny white paint mark on the left hinge.",
  status: "pending", reviewer: nil, reviewed_at: nil, collected_at: nil
)
claim.save!
library_item.update!(status: "claim_pending")

puts "Seeded 2 zones, 3 facilities, 4 users, 5 items, and 3 claims."
puts "Student accounts: alex.chan@student.cuhk.edu.hk / DemoPass123!"
puts "Staff accounts: library.staff@library.cuhk.edu.hk / StaffPass123!"
puts "               sports.staff@sports.cuhk.edu.hk / StaffPass123!"
