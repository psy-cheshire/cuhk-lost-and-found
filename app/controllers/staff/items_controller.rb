module Staff
  class ItemsController < BaseController
    before_action :set_item, only: %i[show edit update]
    before_action :ensure_item_editable, only: %i[edit update]

    def index
      ItemExpirySweep.call
      @items = @facility.items.preload(:claims).eager_load(:facility).order(found_at: :desc)
      @items = @items.matching(params[:q]) if params[:q].present?
      @items = @items.where(status: params[:status]) if params[:status].present?
      @items = @items.where(category: params[:category]) if params[:category].present?
    end

    def show
      @claims = @item.claims.includes(:user).order(created_at: :asc)
    end

    def new
      @item = @facility.items.new
    end

    def create
      @item = @facility.items.new(item_params)
      if @item.save
        redirect_to staff_item_path(@item), notice: "Found item added to #{@facility.name}."
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit
    end

    def update
      if @item.update(item_params)
        redirect_to staff_item_path(@item), notice: "Item updated."
      else
        render :edit, status: :unprocessable_content
      end
    end

    private

    def ensure_item_editable
      return if @item.editable?

      redirect_to staff_item_path(@item), alert: "Approved or collected items cannot be edited."
    end

    def set_item
      @item = @facility.items.preload(:claims).eager_load(:facility).find(params[:id])
    end

    def item_params
      params.require(:item).permit(:title, :category, :found_at)
    end
  end
end
