module Staff
  class ClaimsController < BaseController
    before_action :set_claim, only: %i[show approve reject collect]

    def index
      @claims = @facility.claims.includes(:item, :user).order(created_at: :asc)
      @claims = @claims.where(status: params[:status]) if params[:status].present?
      @claims = @claims.where(item_id: Item.matching(params[:q]).select(:id)) if params[:q].present?
    end

    def show
    end

    def approve
      ClaimApproval.new(claim: @claim, reviewer: current_user).call
      redirect_to staff_claim_path(@claim),
                  notice: "Claim approved. The claimant can now collect the item."
    rescue ClaimApproval::Error => e
      redirect_to staff_claim_path(@claim), alert: e.message
    end

    def collect
      ClaimCollection.new(claim: @claim, reviewer: current_user).call
      redirect_to staff_claim_path(@claim), notice: "Collection recorded."
    rescue ClaimCollection::Error => e
      redirect_to staff_claim_path(@claim), alert: e.message
    end

    def reject
      ClaimRejection.new(claim: @claim, reviewer: current_user).call
      redirect_to staff_claim_path(@claim),
                  notice: "Claim rejected. The item remains open if other claims are pending."
    rescue ClaimRejection::Error => e
      redirect_to staff_claim_path(@claim), alert: e.message
    end

    private

    def set_claim
      @claim = @facility.claims.includes(:user, item: [ :facility, :claims ]).find(params[:id])
    end
  end
end
