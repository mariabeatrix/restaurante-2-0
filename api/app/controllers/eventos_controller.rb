# Canal em tempo real (Server-Sent Events): a tela da equipe fica ouvindo as mudanças de status.
class EventosController < ApplicationController
  include ActionController::Live
  before_action :exigir_equipe

  def show
    response.headers["Content-Type"] = "text/event-stream"
    response.headers["Cache-Control"] = "no-cache"
    response.headers["X-Accel-Buffering"] = "no"

    fila = EventosStatus.assinar
    loop do
      evento = fila.pop(timeout: 15)
      # Sem eventos por 15 s, envia um comentário. Assim o servidor percebe quando o navegador fechou.
      response.stream.write(evento ? "event: status\ndata: #{evento.to_json}\n\n" : ": ping\n\n")
    end
  rescue IOError, ActionController::Live::ClientDisconnected
    # O navegador fechou a conexão
  ensure
    EventosStatus.cancelar(fila) if fila
    response.stream.close
  end
end