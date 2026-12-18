# Sabor do Sertão · Versão Ruby on Rails

Mesma proposta do projeto em Java: o cliente faz o pedido pela mesa e acompanha as etapas, e a equipe atende pelo painel com login.

Tecnologias: Ruby on Rails (API), worker separado, RabbitMQ, PostgreSQL, React e Docker Compose.

## Como rodar

1. Deixe o Docker Desktop aberto.
2. Crie um arquivo `.env` na raiz com:

   ```
   FUNCIONARIO_NUMERO=280307
   FUNCIONARIO_SENHA=guest26
   WEBHOOK_SECRET=troque-por-um-segredo-longo
   ```

3. Suba tudo com um comando:

   ```bash
   docker compose up --build -d
   ```

4. Acesse:
   - Cliente: http://localhost:3000
   - Equipe: http://localhost:3000/funcionario.html

Para desligar: `docker compose down`.

## Como funciona

- Cada pedido é gravado no PostgreSQL e publicado no RabbitMQ.
- O worker consome a fila, avisa a cozinha e avança cada pedido a cada 20 segundos: Na fila, Em preparo, Pronto e Entregue.
- Cada mudança de status passa pelo webhook, que envia o evento em tempo real para a tela da equipe.
- Pedido entregue sai da fila da cozinha.