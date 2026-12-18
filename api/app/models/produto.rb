class Produto < ApplicationRecord
  TIPOS = %w[PRATO BEBIDA].freeze

  validates :nome, :tipo, :preco, presence: true
  validates :tipo, inclusion: { in: TIPOS }

  scope :disponiveis, -> { where(disponivel: true).order(:nome) }

  def to_api
    { id: id, nome: nome, tipo: tipo, preco: preco.to_f, disponivel: disponivel }
  end
end