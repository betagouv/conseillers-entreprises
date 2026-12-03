class CreateSentMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :sent_messages do |t|
      t.timestamps
      t.string :action_name, null: false
      t.string :to, null: false
      t.string :sent_at, null: false
      t.string :message_identifier, null: false
      t.string :last_event, null: true
      t.datetime :last_event_at, null: true

      t.index :to
      t.index :message_identifier, unique: true
    end
  end
end
