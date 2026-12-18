class WebhookController < ApplicationController
  before_action :validar_segredo, only: :receber
  before_action :exigir_equipe, only: :historico

  # Recebe cada mudança de status enviada pelo worker e pela própria API
  def receber
    EventosStatus.registrar(params.permit(:pedidoId, :mesa, :status, :mensagem, :ocorridoEm).to_h)
    head :accepted
  end

  def historico
    render json: EventosStatus.historico
  end

  private

  def validar_segredo
    esperado = ENV.fetch("WEBHOOK_SECRET", "")
    recebido = request.headers["X-Webhook-Token"].to_s
    return if esperado.present? && ActiveSupport::SecurityUtils.secure_compare(recebido, esperado)

    head :unauthorized
  end
end