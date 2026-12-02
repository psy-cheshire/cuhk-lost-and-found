class AddCollectedClaimStatus < ActiveRecord::Migration[8.1]
  def up
    remove_index :claims, name: "index_claims_on_approved_item"
    add_index :claims, :item_id, unique: true,
              where: "status IN ('approved', 'collected')",
              name: "index_claims_on_successful_item"
  end

  def down
    remove_index :claims, name: "index_claims_on_successful_item"
    add_index :claims, :item_id, unique: true, where: "status = 'approved'",
              name: "index_claims_on_approved_item"
  end
end
