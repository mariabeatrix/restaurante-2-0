class GarcomController < ApplicationController
  before_action :exigir_equipe

  def entregue
    render json: PedidoFluxo.marcar_entregue(params[:pedido_id]).to_api
  end
end