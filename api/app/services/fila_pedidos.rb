# Publica cada pedido novo na fila do RabbitMQ.
# A conexão é compartilhada entre as requisições e recriada se cair.
class FilaPedidos
  NOME = "pedidos.novos".freeze
  MUTEX = Mutex.new

  def self.publicar(pedido)
    mensagem = {
      pedidoId: pedido.id,
      mesa: pedido.mesa,
      itens: pedido.itens.map { |i| { nome: i.produto.nome, quantidade: i.quantidade } }
    }.to_json

    canal = conexao.create_channel
    canal.queue(NOME, durable: true).publish(mensagem, persistent: true, content_type: "application/json")
  rescue StandardError => e
    # O pedido já está salvo no banco. Se a fila estiver fora do ar, a automação continua funcionando.
    puts "Falha ao publicar pedido #{pedido.id} na fila: #{e.message}"
  ensure
    canal&.close
  end

  def self.conexao
    MUTEX.synchronize do
      @conexao = nil unless @conexao&.open?
      @conexao ||= nova_conexao
    end
  end

  def self.nova_conexao
    Bunny.new(
      host: ENV.fetch("RABBIT_HOST", "localhost"),
      username: ENV.fetch("RABBIT_USER", "guest"),
      password: ENV.fetch("RABBIT_PASSWORD", "guest")
    ).tap(&:start)
  end
end