class CreateProdutos < ActiveRecord::Migration[7.2]
  def change
    create_table :produtos do |t|
      t.string :nome, null: false
      t.string :tipo, null: false
      t.decimal :preco, precision: 10, scale: 2, null: false
      t.boolean :disponivel, null: false, default: true
      t.timestamps
    end
  end
end