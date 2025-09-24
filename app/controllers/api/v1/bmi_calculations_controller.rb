class Api::V1::BmiCalculationsController < ApplicationController
  def calculate
    weight = params[:weight]&.to_f
    height = params[:height]&.to_f

    unless weight.present? && height.present? && weight > 0 && height > 0
      return render json: { 
        error: 'Weight and height must be positive numbers' 
      }, status: :bad_request
    end

    begin
      calculator = BmiCalculatorService.new(weight, height)
      result = calculator.calculate
      
      if result
        render json: result
      else
        render json: { error: 'Unable to calculate BMI' }, status: :internal_server_error
      end
    rescue => e
      Rails.logger.error "BMI calculation error: #{e.message}"
      render json: { error: 'Internal server error' }, status: :internal_server_error
    end
  end
end
