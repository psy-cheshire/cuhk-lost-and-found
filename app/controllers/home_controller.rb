class HomeController < ApplicationController
  def index
    ItemExpirySweep.call
    @featured_items = Item.open_for_claims
      .preload(:claims)
      .eager_load(facility: :zone)
      .order(found_at: :desc)
      .limit(6)
  end
end
