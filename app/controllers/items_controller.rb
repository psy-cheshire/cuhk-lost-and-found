class ItemsController < ApplicationController
  def index
    Item.expire_due!
    @items = filtered_items(Item.available_now.includes(facility: :zone))
    @zones = Zone.includes(:facilities).order(:name)
    @facilities = Facility.order(:name)
    @categories = Item::CATEGORIES
  end

  def show
    @item = Item.available_now.includes(facility: :zone).find(params[:id])
  end

  private

  def filtered_items(scope)
    scope = scope.matching(params[:q]) if params[:q].present?
    scope = scope.where(facility_id: params[:facility_id]) if params[:facility_id].present?
    scope = scope.joins(:facility).where(facilities: { zone_id: params[:zone_id] }) if params[:zone_id].present?
    scope = scope.where(category: params[:category]) if params[:category].present?
    scope.order(found_at: :desc)
  end
end
