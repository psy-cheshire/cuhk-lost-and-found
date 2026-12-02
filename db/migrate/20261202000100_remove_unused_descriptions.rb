class RemoveUnusedDescriptions < ActiveRecord::Migration[8.1]
  def change
    remove_column :items, :description, :text
    remove_column :facilities, :description, :text
  end
end
