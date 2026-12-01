module Staff
  class DashboardController < BaseController
    def show
      @item_count = @facility.items.count
      @available_count = @facility.items.available_now.count
      @pending_claim_count = @facility.claims.pending.count
      @recent_claims = @facility.claims.includes(:item, :user).order(created_at: :desc).limit(6)
    end
  end
end
