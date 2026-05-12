class RemoveUnusedPhotoColumns < ActiveRecord::Migration[8.0]
  def change
    # Remove unused photo columns that were replaced by Active Storage
    remove_column :lost_items, :photos, :text
    remove_column :found_items, :photos, :text
    remove_column :users, :profile_photo, :string
  end
end
