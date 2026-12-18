# Guarda as últimas mudanças de status e repassa cada uma às telas da equipe conectadas.
class EventosStatus
  LIMITE = 200

  @historico = []
  @ouvintes = []
  @mutex = Mutex.new

  class << self
    def registrar(evento)
      @mutex.synchronize do
        @historico.unshift(evento)
        @historico.pop if @historico.size > LIMITE
        @ouvintes.each { |fila| fila << evento }
      end
    end

    def historico
      @mutex.synchronize { @historico.dup }
    end

    def assinar
      fila = Queue.new
      @mutex.synchronize { @ouvintes << fila }
      fila
    end

    def cancelar(fila)
      @mutex.synchronize { @ouvintes.delete(fila) }
    end
  end
end