class PedidoServico
  MAXIMO_ITENS = 20

  def criar(mesa:, itens:)
    numero = mesa.to_i
    raise ErroDeNegocio, "Informe o número da mesa (de 1 a 99)." unless (1..99).cover?(numero)
    raise ErroDeNegocio, "Escolha pelo menos um item." if itens.blank?
    raise ErroDeNegocio, "Um pedido aceita no máximo #{MAXIMO_ITENS} itens." if itens.size > MAXIMO_ITENS

    pedido = Pedido.new(mesa: numero)
    itens.each do |item|
      produto = Produto.find(item[:produtoId])
      raise ErroDeNegocio, "#{produto.nome} está indisponível." unless produto.disponivel

      pedido.itens.build(produto: produto, quantidade: item[:quantidade].to_i)
    end

    pedido.save!
    FilaPedidos.publicar(pedido)
    pedido
  end
end