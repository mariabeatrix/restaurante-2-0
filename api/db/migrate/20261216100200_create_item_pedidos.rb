class CreateItemPedidos < ActiveRecord::Migration[7.2]
  def change
    create_table :item_pedidos do |t|
      t.references :pedido, null: false, foreign_key: true
      t.references :produto, null: false, foreign_key: true
      t.integer :quantidade, null: false
      t.boolean :em_preparo, null: false, default: false
      t.timestamps
    end
  end
end