class CreateResourceReservations < ActiveRecord::Migration[8.1]
  def change
    enable_extension "btree_gist" unless extension_enabled?("btree_gist")

    create_table :shared_resources do |t|
      t.references :household, null: false, foreign_key: true
      t.string :name, limit: 100, null: false
      t.text :description
      t.timestamps
    end
    add_index :shared_resources, "household_id, lower(name)", unique: true,
              name: "index_shared_resources_on_household_and_name"

    create_table :reservations do |t|
      t.references :shared_resource, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.string :purpose, limit: 200
      t.timestamps
    end
    add_check_constraint :reservations, "ends_at > starts_at", name: "reservations_positive_duration"
    # Half-open intervals allow back-to-back bookings. Unlike a Rails validation,
    # this also rejects conflicting writes arriving at the same time.
    add_exclusion_constraint :reservations,
                             "shared_resource_id WITH =, tsrange(starts_at, ends_at, '[)') WITH &&",
                             using: :gist, name: "reservations_no_overlap"
  end
end
