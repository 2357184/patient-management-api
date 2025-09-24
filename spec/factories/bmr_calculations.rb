FactoryBot.define do
  factory :bmr_calculation do
    association :patient
    formula { ['mifflin_st_jeor', 'harris_benedict'].sample }
    result { Faker::Number.decimal(l_digits: 4, r_digits: 2) }
    calculated_at { Faker::Time.recent(days: 30) }
  end
end
