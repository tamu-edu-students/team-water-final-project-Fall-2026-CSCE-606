class CreateHouseholdActivities < ActiveRecord::Migration[8.1]
  def change
    create_table :household_activities do |t|
      t.references :household, null: false,
                   foreign_key: { on_delete: :cascade }

      t.references :user, null: true,
                   foreign_key: { on_delete: :nullify }

      t.string :actor_name, null: false
      t.string :category, null: false
      t.string :action, null: false
      t.string :subject_name, null: false
      t.text :description, null: false

      t.timestamps
    end

    add_index :household_activities,
              [ :household_id, :created_at ]

    add_index :household_activities,
              [ :household_id, :category, :created_at ]
  end
end
