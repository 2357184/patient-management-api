class Api::V1::BmrCalculationsController < ApplicationController
  def calculate
    patient = Patient.find(params[:patient_id])
    formula = params[:formula]

    unless BmrCalculatorService::FORMULAS.include?(formula)
      return render json: { 
        error: "Invalid formula. Supported formulas: #{BmrCalculatorService::FORMULAS.join(', ')}" 
      }, status: :bad_request
    end

    begin
      calculator = BmrCalculatorService.new(patient, formula)
      result = calculator.calculate
      
      render json: result, status: :created
    rescue ArgumentError => e
      render json: { error: e.message }, status: :bad_request
    rescue ActiveRecord::RecordNotFound
      render json: { error: 'Patient not found' }, status: :not_found
    rescue => e
      render json: { error: 'Internal server error' }, status: :internal_server_error
    end
  end

  def index
    calculations = BmrCalculation.includes(:patient).recent
    
    # Пагинация
    limit = params[:limit]&.to_i || 20
    offset = params[:offset]&.to_i || 0
    
    calculations = calculations.limit(limit).offset(offset)
    
    render json: {
      bmr_calculations: calculations.map { |calc| bmr_calculation_json(calc) },
      total: BmrCalculation.count,
      limit: limit,
      offset: offset
    }
  end

  private

  def bmr_calculation_json(calculation)
    {
      id: calculation.id,
      patient: {
        id: calculation.patient.id,
        full_name: calculation.patient.full_name,
        age: calculation.patient.age,
        gender: calculation.patient.gender,
        height: calculation.patient.height,
        weight: calculation.patient.weight
      },
      formula: calculation.formula,
      result: calculation.result,
      calculated_at: calculation.calculated_at
    }
  end
end
