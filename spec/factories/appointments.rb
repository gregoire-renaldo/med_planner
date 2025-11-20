FactoryBot.define do
  factory :appointment do
    association :user
    association :professional, factory: [ :user, :professional ]
    start_time { 1.day.from_now.change(hour: 10, min: 0) }
    end_time { start_time ? start_time + 30.minutes : nil }
    appointment_type { :in_practice }
    category { :liberal }
    status { :pending }
    appointment_for_first_name { Faker::Name.first_name }
    appointment_for_last_name { Faker::Name.last_name }
    appointment_for_email { Faker::Internet.email }
    appointment_for_phone { Faker::PhoneNumber.cell_phone }

    trait :confirmed do
      status { :confirmed }
    end

    trait :canceled do
      status { :canceled }
    end
  end
end
