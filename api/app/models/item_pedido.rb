class ItemPedido < ApplicationRecord
  belongs_to :pedido
  belongs_to :produto

  validates :quantidade, numericality: { only_integer: true, in: 1..20 }

  def to_api
    {
      id: id,
      quantidade: quantidade,
      emPreparo: em_preparo,
      produto: { id: produto.id, nome: produto.nome }
    }
  end
end