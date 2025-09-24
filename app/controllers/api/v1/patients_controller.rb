class Api::V1::PatientsController < ApplicationController
  before_action :set_patient, only: [:show, :update, :destroy, :bmr_history]

  def index
    @patients = Patient.includes(:doctors)
    
    # Применяем фильтры
    @patients = @patients.by_full_name(params[:full_name]) if params[:full_name].present?
    @patients = @patients.by_gender(params[:gender]) if params[:gender].present?
    @patients = @patients.by_age_range(params[:start_age], params[:end_age]) if params[:start_age].present? || params[:end_age].present?
    
    # Пагинация
    limit = params[:limit]&.to_i || 20
    offset = params[:offset]&.to_i || 0
    
    @patients = @patients.limit(limit).offset(offset)
    
    render json: {
      patients: @patients.map { |patient| patient_json(patient) },
      total: Patient.count,
      limit: limit,
      offset: offset
    }
  end

  def show
    render json: patient_json(@patient)
  end

  def create
    @patient = Patient.new(patient_params)
    
    if @patient.save
      # Добавляем врачей если указаны
      if params[:doctor_ids].present?
        @patient.doctor_ids = params[:doctor_ids]
      end
      
      render json: patient_json(@patient), status: :created
    else
      render json: { errors: @patient.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @patient.update(patient_params)
      # Обновляем врачей если указаны
      if params[:doctor_ids].present?
        @patient.doctor_ids = params[:doctor_ids]
      end
      
      render json: patient_json(@patient)
    else
      render json: { errors: @patient.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @patient.destroy
    head :no_content
  end

  def bmr_history
    calculations = @patient.bmr_calculations.recent
    
    # Пагинация
    limit = params[:limit]&.to_i || 20
    offset = params[:offset]&.to_i || 0
    
    calculations = calculations.limit(limit).offset(offset)
    
    render json: {
      bmr_calculations: calculations.map { |calc| bmr_calculation_json(calc) },
      total: @patient.bmr_calculations.count,
      limit: limit,
      offset: offset
    }
  end

  private

  def set_patient
    @patient = Patient.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Patient not found' }, status: :not_found
  end

  def patient_params
    params.require(:patient).permit(:first_name, :last_name, :middle_name, :birthday, :gender, :height, :weight)
  end

  def patient_json(patient)
    {
      id: patient.id,
      first_name: patient.first_name,
      last_name: patient.last_name,
      middle_name: patient.middle_name,
      full_name: patient.full_name,
      birthday: patient.birthday,
      gender: patient.gender,
      height: patient.height,
      weight: patient.weight,
      age: patient.age,
      bmi: patient.bmi,
      doctors: patient.doctors.map { |doctor| doctor_json(doctor) },
      created_at: patient.created_at,
      updated_at: patient.updated_at
    }
  end

  def doctor_json(doctor)
    {
      id: doctor.id,
      first_name: doctor.first_name,
      last_name: doctor.last_name,
      middle_name: doctor.middle_name,
      full_name: doctor.full_name
    }
  end

  def bmr_calculation_json(calculation)
    {
      id: calculation.id,
      formula: calculation.formula,
      result: calculation.result,
      calculated_at: calculation.calculated_at
    }
  end
end
