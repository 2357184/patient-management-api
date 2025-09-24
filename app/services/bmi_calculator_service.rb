class BmiCalculatorService
  include HTTParty
  base_uri 'https://bmi-calculator-api.p.rapidapi.com'

  def initialize(weight, height)
    @weight = weight
    @height = height
  end

  def calculate
    # Сначала пробуем внешний API
    begin
      external_result = calculate_via_external_api
      return external_result if external_result
    rescue => e
      Rails.logger.error "External BMI API failed: #{e.message}"
    end

    # Если внешний API не работает, используем локальный расчет
    calculate_locally
  end

  private

  def calculate_via_external_api
    options = {
      headers: {
        'X-RapidAPI-Key' => ENV['RAPIDAPI_KEY'] || 'demo_key',
        'X-RapidAPI-Host' => 'bmi-calculator-api.p.rapidapi.com'
      },
      query: {
        weight: @weight,
        height: @height
      }
    }

    response = self.class.get('/bmi', options)
    
    if response.success?
      parse_external_response(response)
    else
      nil
    end
  end

  def parse_external_response(response)
    data = response.parsed_response
    
    {
      bmi: data['bmi']&.to_f&.round(2),
      category: data['category'] || determine_category(data['bmi']&.to_f),
      source: 'external_api'
    }
  end

  def calculate_locally
    return nil unless @weight.present? && @height.present?
    
    height_in_meters = @height / 100.0
    bmi = @weight / (height_in_meters ** 2)
    
    {
      bmi: bmi.round(2),
      category: determine_category(bmi),
      source: 'local_calculation'
    }
  end

  def determine_category(bmi)
    return 'unknown' unless bmi

    case bmi
    when 0..18.5
      'underweight'
    when 18.5..24.9
      'normal'
    when 25.0..29.9
      'overweight'
    when 30.0..Float::INFINITY
      'obese'
    else
      'unknown'
    end
  end
end
