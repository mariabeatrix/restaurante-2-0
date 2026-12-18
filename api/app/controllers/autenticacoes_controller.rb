class AutenticacoesController < ApplicationController
  def create
    token = AutenticacaoServico.entrar(params[:numero], params[:senha])
    render json: { token: token }
  end
end