require 'rails_helper'

RSpec.describe Patient, type: :model do
  describe 'validations' do
    it 'is valid with valid attributes' do
      patient = build(:patient)
      expect(patient).to be_valid
    end

    it 'is not valid without a first_name' do
      patient = build(:patient, first_name: nil)
      expect(patient).not_to be_valid
    end

    it 'is not valid without a last_name' do
      patient = build(:patient, last_name: nil)
      expect(patient).not_to be_valid
    end

    it 'is not valid without a birthday' do
      patient = build(:patient, birthday: nil)
      expect(patient).not_to be_valid
    end

    it 'is not valid without a gender' do
      patient = build(:patient, gender: nil)
      expect(patient).not_to be_valid
    end

    it 'is not valid with invalid gender' do
      patient = build(:patient, gender: 'other')
      expect(patient).not_to be_valid
    end

    it 'is not valid without height' do
      patient = build(:patient, height: nil)
      expect(patient).not_to be_valid
    end

    it 'is not valid without weight' do
      patient = build(:patient, weight: nil)
      expect(patient).not_to be_valid
    end

    it 'enforces uniqueness constraint' do
      existing_patient = create(:patient)
      duplicate_patient = build(:patient,
        first_name: existing_patient.first_name,
        last_name: existing_patient.last_name,
        middle_name: existing_patient.middle_name,
        birthday: existing_patient.birthday
      )
      expect(duplicate_patient).not_to be_valid
    end
  end

  describe 'associations' do
    it 'has many doctors through patient_doctors' do
      patient = create(:patient)
      doctor1 = create(:doctor)
      doctor2 = create(:doctor)
      
      patient.doctors << [doctor1, doctor2]
      
      expect(patient.doctors).to include(doctor1, doctor2)
    end

    it 'has many bmr_calculations' do
      patient = create(:patient)
      calculation = create(:bmr_calculation, patient: patient)
      
      expect(patient.bmr_calculations).to include(calculation)
    end
  end

  describe 'methods' do
    let(:patient) { create(:patient, first_name: 'John', last_name: 'Doe', middle_name: 'Smith') }

    describe '#full_name' do
      it 'returns the full name' do
        expect(patient.full_name).to eq('John Doe Smith')
      end

      it 'handles missing middle name' do
        patient.middle_name = nil
        expect(patient.full_name).to eq('John Doe')
      end
    end

    describe '#age' do
      it 'calculates age correctly' do
        patient.birthday = 30.years.ago.to_date
        expect(patient.age).to eq(30)
      end
    end

    describe '#bmi' do
      it 'calculates BMI correctly' do
        patient.height = 180
        patient.weight = 75
        expected_bmi = (75 / (1.8 ** 2)).round(2)
        expect(patient.bmi).to eq(expected_bmi)
      end
    end
  end

  describe 'scopes' do
    let!(:male_patient) { create(:patient, gender: 'male') }
    let!(:female_patient) { create(:patient, gender: 'female') }

    describe '.by_gender' do
      it 'filters by gender' do
        expect(Patient.by_gender('male')).to include(male_patient)
        expect(Patient.by_gender('male')).not_to include(female_patient)
      end
    end

    describe '.by_full_name' do
      it 'searches by name' do
        expect(Patient.by_full_name(male_patient.first_name)).to include(male_patient)
      end
    end
  end
end
