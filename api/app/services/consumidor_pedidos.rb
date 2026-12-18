# Lê cada pedido da fila do RabbitMQ e avisa a cozinha.
class ConsumidorPedidos
  def self.iniciar
    canal = FilaPedidos.conexao.create_channel
    fila = canal.queue(FilaPedidos::NOME, durable: true)
    puts "Worker aguardando pedidos na fila #{FilaPedidos::NOME}"

    fila.subscribe(manual_ack: true, block: true) do |info, _propriedades, corpo|
      processar(corpo)
      canal.ack(info.delivery_tag)
    rescue StandardError => e
      puts "Erro ao processar mensagem: #{e.message}"
      canal.reject(info.delivery_tag, false)
    end
  end

  def self.processar(corpo)
    dados = JSON.parse(corpo)
    resumo = dados["itens"].map { |i| "#{i['quantidade']}x #{i['nome']}" }.join(", ")
    puts "Novo pedido da fila: mesa #{dados['mesa']} -> #{resumo}"

    NotificacaoServico.enviar(pedido_id: dados["pedidoId"], mesa: dados["mesa"],
                              status: "RECEBIDO", mensagem: "Cozinha notificada: #{resumo}")
  end
end