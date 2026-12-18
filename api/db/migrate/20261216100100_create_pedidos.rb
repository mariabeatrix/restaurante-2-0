class CreatePedidos < ActiveRecord::Migration[7.2]
  def change
    create_table :pedidos do |t|
      t.integer :mesa, null: false
      t.string :status, null: false, default: "RECEBIDO"
      t.datetime :ultima_mudanca, null: false
      t.string :codigo_acompanhamento, null: false
      t.integer :lock_version, null: false, default: 0
      t.timestamps
    end
    add_index :pedidos, :codigo_acompanhamento, unique: true
  end
end