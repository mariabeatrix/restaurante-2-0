require "net/http"
require "json"

# Envia cada mudança de status ao webhook. Falhas aparecem no log e não travam o fluxo.
class NotificacaoServico
  def self.enviar(pedido_id:, mesa:, status:, mensagem:)
    evento = {
      pedidoId: pedido_id,
      mesa: mesa,
      status: status,
      mensagem: mensagem,
      ocorridoEm: Time.current.iso8601(3)
    }
    puts "Pedido #{pedido_id} (mesa #{mesa}) -> #{status}: #{mensagem}"

    uri = URI(ENV.fetch("WEBHOOK_URL", "http://api:8080/webhook/status"))
    requisicao = Net::HTTP::Post.new(uri, "Content-Type" => "application/json",
                                          "X-Webhook-Token" => ENV.fetch("WEBHOOK_SECRET", ""))
    requisicao.body = evento.to_json

    resposta = Net::HTTP.start(uri.host, uri.port, read_timeout: 5) { |http| http.request(requisicao) }
    puts "Webhook respondeu #{resposta.code}" unless resposta.is_a?(Net::HTTPSuccess)
  rescue StandardError => e
    puts "Falha ao enviar webhook: #{e.message}"
  end
end