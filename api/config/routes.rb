Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  get "produtos", to: "produtos#index"
  post "pedidos", to: "pedidos#create"
  get "pedidos/fila", to: "pedidos#fila"
  get "acompanhar/:codigo", to: "acompanhamentos#show"

  post "auth/funcionario", to: "autenticacoes#create"

  post "cozinha/pedidos/:pedido_id/itens/:item_id/preparando", to: "cozinha#item_em_preparo"
  post "cozinha/pedidos/:pedido_id/pronto", to: "cozinha#pronto"
  post "garcom/pedidos/:pedido_id/entregue", to: "garcom#entregue"

  post "webhook/status", to: "webhook#receber"
  get "webhook/historico", to: "webhook#historico"
  get "webhook/eventos", to: "eventos#show"
end