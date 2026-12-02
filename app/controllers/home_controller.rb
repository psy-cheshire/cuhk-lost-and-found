class HomeController < ApplicationController
  def index
    Item.expire_due!
    @featured_items = Item.open_for_claims.includes(facility: :zone).order(found_at: :desc).limit(6)
  end
end
