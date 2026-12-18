class CozinhaController < ApplicationController
  before_action :exigir_equipe

  def item_em_preparo
    render json: PedidoFluxo.marcar_item_em_preparo(params[:pedido_id], params[:item_id]).to_api
  end

  def pronto
    render json: PedidoFluxo.marcar_pronto(params[:pedido_id]).to_api
  end
end