class CreateCuhkLostAndFoundSchema < ActiveRecord::Migration[7.2]
  def change
    create_table :zones do |t|
      t.string :name, null: false
      t.timestamps
    end
    add_index :zones, :name, unique: true

    create_table :facilities do |t|
      t.references :zone, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.text :description
      t.timestamps
    end
    add_index :facilities, :name, unique: true
    add_index :facilities, :slug, unique: true

    create_table :users do |t|
      t.references :facility, foreign_key: true
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :role, null: false, default: "user"
      t.timestamps
    end
    add_index :users, "lower(email)", unique: true

    create_table :items do |t|
      t.references :facility, null: false, foreign_key: true
      t.string :reference_code, null: false
      t.string :title, null: false
      t.text :description
      t.string :category, null: false
      t.datetime :found_at, null: false
      t.datetime :expires_at, null: false
      t.string :status, null: false, default: "available"
      t.datetime :collected_at
      t.timestamps
    end
    add_index :items, :reference_code, unique: true
    add_index :items, %i[status expires_at]
    add_index :items, %i[facility_id status]

    create_table :claims do |t|
      t.references :item, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :reviewer, foreign_key: { to_table: :users }
      t.text :contact_information, null: false
      t.text :ownership_evidence
      t.string :status, null: false, default: "pending"
      t.datetime :reviewed_at
      t.datetime :collected_at
      t.timestamps
    end
    add_index :claims, %i[item_id user_id], unique: true
    add_index :claims, :item_id, unique: true, where: "status = 'approved'",
              name: "index_claims_on_approved_item"
    add_index :claims, %i[item_id status]
  end
end
