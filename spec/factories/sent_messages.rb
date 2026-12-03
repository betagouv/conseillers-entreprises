FactoryBot.define do
  factory :sent_message do
    action_name { 'MyMailer#send_thing' }
    to { Faker::Internet.unique.email }
    sent_at { Time.zone.now }
    message_identifier { "#{Faker::Internet.uuid}@test.local" }
  end
end
