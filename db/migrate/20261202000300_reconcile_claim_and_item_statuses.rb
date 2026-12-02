class ReconcileClaimAndItemStatuses < ActiveRecord::Migration[8.1]
  def up
    Claim.includes(:item).where(status: "approved").find_each do |claim|
      next unless claim.item&.collected?

      claim.update_columns(
        status: "collected",
        collected_at: claim.collected_at || claim.item.collected_at || Time.current
      )
    end

    Item.includes(:claims).where(status: "available").find_each do |item|
      item.update_columns(status: "claim_pending") if item.claims.where(status: %w[pending approved]).exists?
    end

    Item.includes(:claims).where(status: "claim_pending").find_each do |item|
      item.update_columns(status: "available") if item.claims.where(status: %w[pending approved]).none?
    end
  end

  def down
    # Data repair is intentionally irreversible.
  end
end
