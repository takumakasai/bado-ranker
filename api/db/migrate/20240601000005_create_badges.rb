class CreateBadges < ActiveRecord::Migration[7.1]
  def change
    create_table :badges do |t|
      t.string :name, null: false
      t.string :icon, null: false
      t.text :description

      t.timestamps
    end

    add_index :badges, :name, unique: true
  end
end
