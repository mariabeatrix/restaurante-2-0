# Login da equipe: guarda só o hash da senha, bloqueia após 5 erros e emite tokens com validade de 8 horas.
class AutenticacaoServico
  NUMERO = ENV.fetch("FUNCIONARIO_NUMERO", "280307")
  HASH_SENHA = BCrypt::Password.create(ENV.fetch("FUNCIONARIO_SENHA", "guest26"))
  MAX_TENTATIVAS = 5
  BLOQUEIO = 1.minute
  VALIDADE = 8.hours

  @mutex = Mutex.new
  @tokens = {}
  @falhas = {}

  class << self
    def entrar(numero, senha)
      @mutex.synchronize do
        chave = numero.to_s
        registro = @falhas[chave] || { falhas: 0, bloqueado_ate: nil }
        if registro[:bloqueado_ate]&.future?
          raise ErroDeNegocio.new("Muitas tentativas. Aguarde um minuto.", status: :too_many_requests)
        end

        unless credenciais_validas?(chave, senha.to_s)
          registrar_falha(chave, registro[:falhas] + 1)
          raise ErroDeNegocio.new("Número ou senha inválidos.", status: :unauthorized)
        end

        @falhas.delete(chave)
        token = SecureRandom.hex(32)
        @tokens[token] = VALIDADE.from_now
        token
      end
    end

    def token_valido?(token)
      @mutex.synchronize do
        chave = token.to_s
        validade = @tokens[chave]
        return false unless validade

        return true if validade.future?

        @tokens.delete(chave)
        false
      end
    end

    private

    def credenciais_validas?(numero, senha)
      ActiveSupport::SecurityUtils.secure_compare(numero, NUMERO) && BCrypt::Password.new(HASH_SENHA) == senha
    end

    def registrar_falha(numero, falhas)
      @falhas[numero] =
        if falhas >= MAX_TENTATIVAS
          { falhas: 0, bloqueado_ate: BLOQUEIO.from_now }
        else
          { falhas: falhas, bloqueado_ate: nil }
        end
    end
  end
end