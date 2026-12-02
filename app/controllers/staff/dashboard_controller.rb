module Staff
  class DashboardController < BaseController
    def show
      @item_count = @facility.items.count
      @open_count = @facility.items.open_for_claims.count
      @pending_claim_count = @facility.claims.pending.count
      @recent_claims = @facility.claims.includes(:item, :user).order(created_at: :desc).limit(6)
    end
  end
end
