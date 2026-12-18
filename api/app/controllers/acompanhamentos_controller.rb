class AcompanhamentosController < ApplicationController
  def show
    pedido = Pedido.includes(itens: :produto).find_by!(codigo_acompanhamento: params[:codigo])

    render json: {
      mesa: pedido.mesa,
      status: pedido.status,
      itens: pedido.itens.map { |i| "#{i.quantidade}x #{i.produto.nome}" },
      ultimaMudanca: pedido.ultima_mudanca,
      segundosPorEtapa: Restaurante::TEMPO_ETAPA_SEGUNDOS
    }
  end
end