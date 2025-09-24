class Api::V1::DoctorsController < ApplicationController
  before_action :set_doctor, only: [:show, :update, :destroy]

  def index
    @doctors = Doctor.includes(:patients)
    
    # Пагинация
    limit = params[:limit]&.to_i || 20
    offset = params[:offset]&.to_i || 0
    
    @doctors = @doctors.limit(limit).offset(offset)
    
    render json: {
      doctors: @doctors.map { |doctor| doctor_json(doctor) },
      total: Doctor.count,
      limit: limit,
      offset: offset
    }
  end

  def show
    render json: doctor_json(@doctor)
  end

  def create
    @doctor = Doctor.new(doctor_params)
    
    if @doctor.save
      render json: doctor_json(@doctor), status: :created
    else
      render json: { errors: @doctor.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @doctor.update(doctor_params)
      render json: doctor_json(@doctor)
    else
      render json: { errors: @doctor.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @doctor.destroy
    head :no_content
  end

  private

  def set_doctor
    @doctor = Doctor.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Doctor not found' }, status: :not_found
  end

  def doctor_params
    params.require(:doctor).permit(:first_name, :last_name, :middle_name)
  end

  def doctor_json(doctor)
    {
      id: doctor.id,
      first_name: doctor.first_name,
      last_name: doctor.last_name,
      middle_name: doctor.middle_name,
      full_name: doctor.full_name,
      patients_count: doctor.patients.count,
      created_at: doctor.created_at,
      updated_at: doctor.updated_at
    }
  end
end
