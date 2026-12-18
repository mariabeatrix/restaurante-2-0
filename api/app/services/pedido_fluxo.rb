# Regras das ações da cozinha e do garçom. Cada ação confere o pedido antes de mudar o status.
class PedidoFluxo
  class << self
    def marcar_item_em_preparo(pedido_id, item_id)
      pedido = buscar_na_fila(pedido_id)
      item = pedido.itens.find { |i| i.id == item_id.to_i }
      raise ErroDeNegocio.new("Este item não pertence ao pedido.", status: :not_found) unless item

      Pedido.transaction do
        item.update!(em_preparo: true)
        pedido.avancar_para!("EM_PREPARACAO") if pedido.status == "RECEBIDO"
      end

      notificar(pedido, "Preparando: #{item.produto.nome}")
    end

    def marcar_pronto(pedido_id)
      pedido = buscar_na_fila(pedido_id)
      pedido.avancar_para!("PRONTO")
      notificar(pedido, "Pronto! Garçom, leve o pedido à mesa #{pedido.mesa}")
    end

    def marcar_entregue(pedido_id)
      pedido = buscar_na_fila(pedido_id)
      pedido.avancar_para!("ENTREGUE")
      notificar(pedido, "Entregue à mesa #{pedido.mesa} e removido da fila")
    end

    private

    def buscar_na_fila(pedido_id)
      pedido = Pedido.includes(itens: :produto).find(pedido_id)
      raise ErroDeNegocio.new("Este pedido já foi entregue.", status: :conflict) if pedido.status == "ENTREGUE"

      pedido
    end

    def notificar(pedido, mensagem)
      NotificacaoServico.enviar(pedido_id: pedido.id, mesa: pedido.mesa, status: pedido.status, mensagem: mensagem)
      pedido
    end
  end
end