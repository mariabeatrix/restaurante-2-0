# Erro previsível de regra de negócio. Vira uma resposta HTTP com a mensagem certa.
class ErroDeNegocio < StandardError
  attr_reader :status

  def initialize(mensagem, status: :bad_request)
    super(mensagem)
    @status = status
  end
end