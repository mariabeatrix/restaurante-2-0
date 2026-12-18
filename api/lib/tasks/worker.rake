namespace :worker do
  desc "Automação das etapas e consumo da fila de pedidos"
  task rodar: :environment do
    $stdout.sync = true

    Thread.new do
      loop do
        begin
          AutomacaoPedidos.executar
        rescue StandardError => e
          puts "Erro na automação: #{e.message}"
        end
        sleep AutomacaoPedidos::INTERVALO_SEGUNDOS
      end
    end

    ConsumidorPedidos.iniciar
  end
end