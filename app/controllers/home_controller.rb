class HomeController < ApplicationController
  def index
    ItemExpirySweep.call
    @featured_items = Item.open_for_claims
      .includes(:claims, facility: :zone)
      .order(found_at: :desc)
      .limit(6)
  end
end
