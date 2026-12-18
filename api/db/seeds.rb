# Cardápio inicial. Só insere se a tabela estiver vazia.
if Produto.none?
  [
    ["Baião de Dois", "PRATO", 36.50],
    ["Carne de Sol com Macaxeira", "PRATO", 52.00],
    ["Moqueca de Peixe", "PRATO", 58.00],
    ["Suco de Cajá", "BEBIDA", 9.00],
    ["Caipirinha", "BEBIDA", 18.00],
    ["Água de Coco", "BEBIDA", 7.00]
  ].each do |nome, tipo, preco|
    Produto.create!(nome: nome, tipo: tipo, preco: preco)
  end
end