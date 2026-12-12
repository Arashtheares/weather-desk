class CreateWeatherDesk < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :role, null: false, default: "member"
      t.timestamps
    end
    add_index :users, :email, unique: true

    create_table :locations do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :query, null: false
      t.timestamps
    end

    create_table :audit_events do |t|
      t.references :user, null: false, foreign_key: true
      t.string :action, null: false
      t.integer :resource_id, null: false
      t.timestamps
    end

    create_table :weather_readings do |t|
      t.string :query, null: false
      t.json :data, null: false
      t.datetime :fetched_at, null: false
    end
    add_index :weather_readings, :query, unique: true
  end
end
