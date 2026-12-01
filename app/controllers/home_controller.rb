class HomeController < ApplicationController
  def index
    Item.expire_due!
    @featured_items = Item.available_now.includes(facility: :zone).order(found_at: :desc).limit(6)
    @zones = Zone.includes(:facilities).order(:name)
  end
end
