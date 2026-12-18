class ProdutosController < ApplicationController
  def index
    render json: Produto.disponiveis.map(&:to_api)
  end
end