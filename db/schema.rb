# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2026_12_01_000100) do
  create_table "claims", force: :cascade do |t|
    t.integer "item_id", null: false
    t.integer "user_id", null: false
    t.integer "reviewer_id"
    t.text "contact_information", null: false
    t.text "ownership_evidence"
    t.string "status", default: "pending", null: false
    t.datetime "reviewed_at"
    t.datetime "collected_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id", "status"], name: "index_claims_on_item_id_and_status"
    t.index ["item_id", "user_id"], name: "index_claims_on_item_id_and_user_id", unique: true
    t.index ["item_id"], name: "index_claims_on_approved_item", unique: true, where: "status = 'approved'"
    t.index ["item_id"], name: "index_claims_on_item_id"
    t.index ["reviewer_id"], name: "index_claims_on_reviewer_id"
    t.index ["user_id"], name: "index_claims_on_user_id"
  end

  create_table "facilities", force: :cascade do |t|
    t.integer "zone_id", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_facilities_on_name", unique: true
    t.index ["slug"], name: "index_facilities_on_slug", unique: true
    t.index ["zone_id"], name: "index_facilities_on_zone_id"
  end

  create_table "items", force: :cascade do |t|
    t.integer "facility_id", null: false
    t.string "reference_code", null: false
    t.string "title", null: false
    t.text "description"
    t.string "category", null: false
    t.datetime "found_at", null: false
    t.datetime "expires_at", null: false
    t.string "status", default: "available", null: false
    t.datetime "collected_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["facility_id", "status"], name: "index_items_on_facility_id_and_status"
    t.index ["facility_id"], name: "index_items_on_facility_id"
    t.index ["reference_code"], name: "index_items_on_reference_code", unique: true
    t.index ["status", "expires_at"], name: "index_items_on_status_and_expires_at"
  end

  create_table "users", force: :cascade do |t|
    t.integer "facility_id"
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "role", default: "user", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower(email)", name: "index_users_on_lower_email", unique: true
    t.index ["facility_id"], name: "index_users_on_facility_id"
  end

  create_table "zones", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_zones_on_name", unique: true
  end

  add_foreign_key "claims", "items"
  add_foreign_key "claims", "users"
  add_foreign_key "claims", "users", column: "reviewer_id"
  add_foreign_key "facilities", "zones"
  add_foreign_key "items", "facilities"
  add_foreign_key "users", "facilities"
end
