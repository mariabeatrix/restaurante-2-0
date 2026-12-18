# Avança os pedidos sozinhos: cada etapa dura TEMPO_ETAPA_SEGUNDOS.
class AutomacaoPedidos
  INTERVALO_SEGUNDOS = 2
  MENSAGENS = {
    "EM_PREPARACAO" => "Pedido em preparo na cozinha",
    "PRONTO" => "Pronto! Garçom, leve o pedido à mesa",
    "ENTREGUE" => "Entregue à mesa e removido da fila"
  }.freeze

  def self.executar
    limite = Restaurante::TEMPO_ETAPA_SEGUNDOS.seconds.ago
    Pedido.where.not(status: "ENTREGUE").where("ultima_mudanca <= ?", limite).find_each do |pedido|
      avancar(pedido)
    end
  end

  def self.avancar(pedido)
    proximo = Pedido::PROXIMO_STATUS[pedido.status]
    return unless proximo

    Pedido.transaction do
      pedido.avancar_para!(proximo)
      pedido.itens.update_all(em_preparo: true) if proximo == "EM_PREPARACAO"
    end

    NotificacaoServico.enviar(pedido_id: pedido.id, mesa: pedido.mesa,
                              status: proximo, mensagem: MENSAGENS[proximo])
  rescue ActiveRecord::StaleObjectError
    # Outro processo alterou o pedido primeiro. Tentamos de novo no próximo ciclo.
  end
end