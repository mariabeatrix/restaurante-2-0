class PedidosController < ApplicationController
  before_action :exigir_equipe, only: :fila

  def create
    pedido = PedidoServico.new.criar(mesa: params[:mesa], itens: itens_recebidos)
    render json: pedido.to_api, status: :created
  end

  def fila
    render json: Pedido.na_fila.map(&:to_api)
  end

  private

  def itens_recebidos
    params.fetch(:itens, []).map { |item| item.permit(:produtoId, :quantidade) }
  end
end