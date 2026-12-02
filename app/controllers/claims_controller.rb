class ClaimsController < ApplicationController
  before_action :require_regular_user
  before_action :set_item, only: %i[new create]

  def index
    @claims = current_user.claims.includes(item: { facility: :zone }).order(created_at: :desc)
  end

  def show
    @claim = current_user.claims.includes(item: { facility: :zone }).find(params[:id])
  end

  def new
    @claim = @item.claims.new
  end

  def create
    claim = ClaimSubmission.new(
      item: @item, user: current_user, attributes: claim_params
    ).call
    redirect_to claim_path(claim), notice: "Claim submitted. The facility will review it."
  rescue ClaimSubmission::Error => e
    @claim = @item.claims.new(claim_params)
    @claim.errors.add(:base, e.message)
    render :new, status: :unprocessable_content
  end

  private

  def set_item
    @item = Item.open_for_claims.includes(:facility).find(params[:item_id])
  end

  def claim_params
    params.require(:claim).permit(:contact_information, :ownership_evidence)
  end
end
