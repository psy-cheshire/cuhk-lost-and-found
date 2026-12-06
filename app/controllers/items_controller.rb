class ItemsController < ApplicationController
  def index
    ItemExpirySweep.call
    @items = filtered_items(
      Item.open_for_claims.preload(:claims).eager_load(facility: :zone)
    )
    @zones = Zone.includes(:facilities).order(:name)
    @categories = Item::CATEGORIES
  end

  def show
    @item = Item.open_for_claims.preload(:claims).eager_load(facility: :zone).find(params[:id])
  end

  private

  def filtered_items(scope)
    scope = scope.matching(params[:q]) if params[:q].present?
    scope = scope.where(facility_id: params[:facility_id]) if params[:facility_id].present?
    scope = scope.where(category: params[:category]) if params[:category].present?
    scope.order(found_at: :desc)
  end
end
