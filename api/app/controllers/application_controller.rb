class ApplicationController < ActionController::API
  rescue_from ErroDeNegocio do |erro|
    render json: { erro: erro.message }, status: erro.status
  end

  rescue_from ActiveRecord::RecordNotFound do
    render json: { erro: "Não encontrado." }, status: :not_found
  end

  rescue_from ActiveRecord::RecordInvalid do |erro|
    render json: { erro: erro.record.errors.full_messages.to_sentence }, status: :unprocessable_entity
  end

  rescue_from ActiveRecord::StaleObjectError do
    render json: { erro: "Este pedido acabou de ser alterado. Atualize a tela." }, status: :conflict
  end

  private

  # Só deixa passar quem entrou na área da equipe.
  # O token vem no cabeçalho Authorization ou na URL (usado pelo canal de tempo real).
  def exigir_equipe
    token = request.headers["Authorization"].to_s.delete_prefix("Bearer ").presence || params[:token]
    return if AutenticacaoServico.token_valido?(token)

    raise ErroDeNegocio.new("Acesso restrito à equipe. Entre novamente.", status: :unauthorized)
  end
end