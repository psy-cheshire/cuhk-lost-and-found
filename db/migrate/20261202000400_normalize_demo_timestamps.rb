class NormalizeDemoTimestamps < ActiveRecord::Migration[8.1]
  def up
    now = Time.current

    Item.where("found_at > ?", now).find_each do |item|
      item.update_columns(found_at: now, expires_at: now + 60.days)
    end

    Claim.find_each do |claim|
      reviewed_at = claim.reviewed_at
      reviewed_at = claim.created_at if reviewed_at.present? && reviewed_at < claim.created_at
      collected_at = claim.collected_at
      collected_at = reviewed_at if collected_at.present? && reviewed_at.present? && collected_at < reviewed_at

      claim.update_columns(reviewed_at:, collected_at:) if reviewed_at != claim.reviewed_at || collected_at != claim.collected_at
    end
  end

  def down
    # Data repair is intentionally irreversible.
  end
end
