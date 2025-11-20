FactoryBot.define do
  factory :user do
    email { Faker::Internet.unique.email }
    password { "password123" }
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    phone_number { Faker::PhoneNumber.cell_phone }
    role { :patient }
    validation_status { :approved }

    trait :professional do
      role { :professional }
      profession { "General Practitioner" }
      address { "123 Medical St" }
      city { "Paris" }
      zipcode { "75001" }
    end

    trait :admin do
      role { :admin }
    end

    trait :pending do
      validation_status { :pending }
    end
  end
end
