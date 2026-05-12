class CreateNotifications < ActiveRecord::Migration[8.0]
  def change
    create_table :notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.string :action, null: false
      t.references :notifiable, polymorphic: true, null: false
      t.boolean :read, default: false, null: false
      t.string :message
      t.timestamps
    end
  end
end