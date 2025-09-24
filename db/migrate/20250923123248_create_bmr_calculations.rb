class CreateBmrCalculations < ActiveRecord::Migration[7.1]
  def change
    create_table :bmr_calculations do |t|
      t.references :patient, null: false, foreign_key: true
      t.string :formula
      t.decimal :result
      t.datetime :calculated_at

      t.timestamps
    end
  end
end
