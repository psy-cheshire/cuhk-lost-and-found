module Staff
  class BaseController < ApplicationController
    before_action :require_staff
    before_action :set_facility

    private

    def set_facility
      @facility = current_user&.facility
    end
  end
end
