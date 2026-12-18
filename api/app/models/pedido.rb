class Pedido < ApplicationRecord
  STATUS = %w[RECEBIDO EM_PREPARACAO PRONTO ENTREGUE].freeze
  PROXIMO_STATUS = {
    "RECEBIDO" => "EM_PREPARACAO",
    "EM_PREPARACAO" => "PRONTO",
    "PRONTO" => "ENTREGUE"
  }.freeze

  has_many :itens, class_name: "ItemPedido", dependent: :destroy

  validates :mesa, numericality: { only_integer: true, in: 1..99 }
  validates :status, inclusion: { in: STATUS }
  validates :codigo_acompanhamento, presence: true, uniqueness: true

  before_validation :preparar_novo_pedido, on: :create

  scope :na_fila, -> { where.not(status: "ENTREGUE").includes(itens: :produto).order(:created_at) }

  def pode_ir_para?(novo_status)
    PROXIMO_STATUS[status] == novo_status
  end

  def avancar_para!(novo_status)
    unless pode_ir_para?(novo_status)
      raise ErroDeNegocio.new("Transição inválida: #{status} → #{novo_status}", status: :conflict)
    end

    update!(status: novo_status, ultima_mudanca: Time.current)
  end

  def to_api
    {
      id: id,
      mesa: mesa,
      status: status,
      codigoAcompanhamento: codigo_acompanhamento,
      ultimaMudanca: ultima_mudanca,
      itens: itens.map(&:to_api)
    }
  end

  private

  def preparar_novo_pedido
    self.status ||= "RECEBIDO"
    self.ultima_mudanca ||= Time.current
    self.codigo_acompanhamento ||= SecureRandom.uuid
  end
end