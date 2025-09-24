class CreatePatients < ActiveRecord::Migration[7.1]
  def change
    create_table :patients do |t|
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :middle_name
      t.date :birthday, null: false
      t.string :gender, null: false
      t.integer :height, null: false
      t.decimal :weight, precision: 5, scale: 2, null: false

      t.timestamps
    end

    # Добавляем уникальный индекс на комбинацию полей
    add_index :patients, [:first_name, :last_name, :middle_name, :birthday], 
              unique: true, name: 'index_patients_on_unique_fields'
    
    # Индексы для поиска
    add_index :patients, :gender
    add_index :patients, :birthday
  end
end
