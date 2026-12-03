-- CME: dados mais confiáveis para medir o tempo de cada setor (Fase 1).
-- Pedido do Gabriel, 2026-12-02. Quem roda é o Daniel (ou quem tem acesso ao SQL Editor do Supabase).
--
-- SÓ ADICIONA (colunas, gatilhos e valores padrão). NÃO apaga nem altera nenhum dado existente,
-- e é seguro rodar mais de uma vez (IF NOT EXISTS / CREATE OR REPLACE / DROP TRIGGER IF EXISTS do próprio gatilho).
-- RLS: NÃO é ativado (ligar RLS já zerou dados duas vezes em produção).
-- Enquanto este arquivo NÃO for rodado, o Cronos continua funcionando como antes: a tela só usa as colunas novas
-- depois de ver que elas existem.
--
-- Cada bloco abaixo é de um item da tarefa; os itens seguintes (1.2, 1.3, 1.4) acrescentam blocos neste mesmo arquivo.

-- ═══════════════════════════════════════════════════════════════════════════
-- 1.1 Horários gravados pelo SERVIDOR (relógio do banco), não pelo computador do operador
-- ═══════════════════════════════════════════════════════════════════════════
-- Hoje a tela manda new Date() do navegador em aberto_em / iniciado_em / encerrado_em. Se o relógio do PC estiver
-- errado, o horário gravado fica errado. Os gatilhos abaixo ignoram o horário que o navegador mandar e gravam o do banco:
--   • ao CRIAR um chamado / etapa / tentativa: a hora de abertura/início/tentativa é now();
--   • ao ENCERRAR (encerrado_em passa de vazio para preenchido): a hora é now().
-- Reabrir (encerrado_em voltando a vazio) continua como está. Horários que já estão gravados NÃO são tocados.

ALTER TABLE public.cme_chamados   ALTER COLUMN aberto_em    SET DEFAULT now();
ALTER TABLE public.cme_etapas     ALTER COLUMN iniciado_em  SET DEFAULT now();
ALTER TABLE public.cme_tentativas ALTER COLUMN tentativa_em SET DEFAULT now();

CREATE OR REPLACE FUNCTION public.cme_hora_servidor_chamado() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    NEW.aberto_em := now();
  ELSE
    NEW.aberto_em := OLD.aberto_em;  -- a abertura nunca muda depois de gravada
    IF NEW.encerrado_em IS NOT NULL AND OLD.encerrado_em IS NULL THEN NEW.encerrado_em := now(); END IF;
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION public.cme_hora_servidor_etapa() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    NEW.iniciado_em := now();
  ELSE
    NEW.iniciado_em := OLD.iniciado_em;  -- o início nunca muda depois de gravado
    IF NEW.encerrado_em IS NOT NULL AND OLD.encerrado_em IS NULL THEN NEW.encerrado_em := now(); END IF;
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION public.cme_hora_servidor_tentativa() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN NEW.tentativa_em := now(); END IF;
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS cme_hora_servidor ON public.cme_chamados;
CREATE TRIGGER cme_hora_servidor BEFORE INSERT OR UPDATE ON public.cme_chamados
  FOR EACH ROW EXECUTE FUNCTION public.cme_hora_servidor_chamado();

DROP TRIGGER IF EXISTS cme_hora_servidor ON public.cme_etapas;
CREATE TRIGGER cme_hora_servidor BEFORE INSERT OR UPDATE ON public.cme_etapas
  FOR EACH ROW EXECUTE FUNCTION public.cme_hora_servidor_etapa();

DROP TRIGGER IF EXISTS cme_hora_servidor ON public.cme_tentativas;
CREATE TRIGGER cme_hora_servidor BEFORE INSERT ON public.cme_tentativas
  FOR EACH ROW EXECUTE FUNCTION public.cme_hora_servidor_tentativa();

-- Para desfazer só este bloco:
--   DROP TRIGGER cme_hora_servidor ON public.cme_chamados;  DROP TRIGGER cme_hora_servidor ON public.cme_etapas;
--   DROP TRIGGER cme_hora_servidor ON public.cme_tentativas;
--   DROP FUNCTION public.cme_hora_servidor_chamado(); DROP FUNCTION public.cme_hora_servidor_etapa(); DROP FUNCTION public.cme_hora_servidor_tentativa();

-- ═══════════════════════════════════════════════════════════════════════════
-- 1.2 "Sem prazo" passa a ser VAZIO (null) em vez de 10080 / 10 minutos
-- ═══════════════════════════════════════════════════════════════════════════
-- Só permite gravar vazio em prazo_min (não muda nenhum valor que já esteja gravado).
-- Os 10080 antigos continuam no banco; a tela e as views tratam 10080 como "sem prazo".
ALTER TABLE public.cme_chamados ALTER COLUMN prazo_min DROP NOT NULL;
ALTER TABLE public.cme_etapas   ALTER COLUMN prazo_min DROP NOT NULL;
-- Se algum prazo_min tiver valor padrão (ex.: 10), tire para que um chamado novo nasça sem prazo quando ninguém definir:
ALTER TABLE public.cme_chamados ALTER COLUMN prazo_min DROP DEFAULT;
ALTER TABLE public.cme_etapas   ALTER COLUMN prazo_min DROP DEFAULT;
-- Para desfazer só este bloco: ALTER TABLE public.cme_chamados ALTER COLUMN prazo_min SET DEFAULT 10; (e idem em cme_etapas);
--   o NOT NULL só pode voltar se não houver linha vazia.

-- ═══════════════════════════════════════════════════════════════════════════
-- 1.3 Hora em que o motorista acionou a CME (início real da ocorrência)
-- ═══════════════════════════════════════════════════════════════════════════
-- Duas colunas NOVAS e opcionais. Chamados antigos ficam com elas vazias.
--   motorista_acionou_em  : hora em que o motorista ligou/acionou a CME (a CME informa; pode voltar até 12 h)
--   motorista_acionou_obs : justificativa curta, obrigatória na tela quando a diferença para a abertura passa de 15 min
-- Tempo de reação da CME = aberto_em - motorista_acionou_em.
ALTER TABLE public.cme_chamados
  ADD COLUMN IF NOT EXISTS motorista_acionou_em  timestamptz,
  ADD COLUMN IF NOT EXISTS motorista_acionou_obs text;
-- Para desfazer só este bloco: ALTER TABLE public.cme_chamados DROP COLUMN motorista_acionou_em, DROP COLUMN motorista_acionou_obs;

-- ═══════════════════════════════════════════════════════════════════════════
-- 1.4 Onde cada setor atua (CD / ROTA / APOIO / CME) e tipo de espera de cada etapa
-- ═══════════════════════════════════════════════════════════════════════════
-- cme_setores.local   : onde o setor atua. Editável na janela Setores do CME. Aceita vazio.
-- cme_etapas.tipo_espera : SETOR (área trabalhando), CLIENTE (esperando o cliente; não conta para nenhum setor) ou CME (passo da própria CME).
--   Etapas antigas ficam vazias (as views tratam vazio como SETOR). Só colunas novas, nada existente é apagado.
ALTER TABLE public.cme_setores
  ADD COLUMN IF NOT EXISTS local text CHECK (local IN ('CD', 'ROTA', 'APOIO', 'CME'));
ALTER TABLE public.cme_etapas
  ADD COLUMN IF NOT EXISTS tipo_espera text CHECK (tipo_espera IN ('SETOR', 'CLIENTE', 'CME'));

-- Valores iniciais (só preenche quem ainda está vazio; nunca sobrescreve uma escolha já feita):
UPDATE public.cme_setores SET local = 'CD'
  WHERE local IS NULL AND setor IN ('armazem', 'cftv', 'fiscal', 'sup_seguros', 'aux_devolucao', 'distribuicao');
UPDATE public.cme_setores SET local = 'APOIO'
  WHERE local IS NULL AND setor IN ('comercial', 'financeiro', 'vendedor', 'andersson');
-- logistica, mercado e qualidade ficam SEM local de propósito (o pedido não os cita): escolher na janela Setores.
-- Motorista, Cliente (ROTA) e CME (CME) não são linhas desta tabela: a tela usa esse padrão direto.
-- Para desfazer só este bloco: ALTER TABLE public.cme_setores DROP COLUMN local; ALTER TABLE public.cme_etapas DROP COLUMN tipo_espera;

-- ═══════════════════════════════════════════════════════════════════════════
-- 1.5 Travas do acionamento por área: "Acionei" (hora do servidor) e "Área retornou" (hora real, com justificativa)
-- ═══════════════════════════════════════════════════════════════════════════
-- Tabela NOVA (uma linha por área acionada em cada etapa; etapas com 2 áreas, como Armazém + CFTV, têm 2 linhas).
--   acionado_em           : hora do servidor no clique em "Acionei" (a tela não consegue mandar outra)
--   retorno_em            : hora REAL em que a área respondeu (a CME informa; nunca antes do acionamento nem no futuro: o banco corrige)
--   retorno_registrado_em : hora do servidor no clique em "Área retornou" (atraso de registro = retorno_registrado_em - retorno_em)
--   retorno_justificativa : obrigatória na tela quando o retorno foi registrado mais de 15 min depois de acontecer
--   resolveu_primeiro_retorno : Sim/Não, obrigatório para registrar o retorno
-- Depois de registrado, o retorno NÃO pode mais ser alterado pela tela (o gatilho devolve os valores antigos).
CREATE TABLE IF NOT EXISTS public.cme_acionamentos (
  id                        uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  chamado_id                uuid NOT NULL REFERENCES public.cme_chamados(id),
  etapa_id                  uuid NOT NULL REFERENCES public.cme_etapas(id),
  setor                     text NOT NULL,
  acionado_em               timestamptz NOT NULL DEFAULT now(),
  acionado_por              text,
  retorno_em                timestamptz,
  retorno_registrado_em     timestamptz,
  retorno_registrado_por    text,
  retorno_justificativa     text,
  resolveu_primeiro_retorno boolean,
  retorno_obs               text,
  CONSTRAINT cme_acion_retorno_completo CHECK (retorno_em IS NULL OR resolveu_primeiro_retorno IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS cme_acionamentos_chamado_idx ON public.cme_acionamentos (chamado_id);
CREATE INDEX IF NOT EXISTS cme_acionamentos_etapa_idx   ON public.cme_acionamentos (etapa_id);
GRANT ALL ON public.cme_acionamentos TO anon, authenticated, service_role;   -- RLS segue desligado, como nas outras tabelas do CME

CREATE OR REPLACE FUNCTION public.cme_hora_servidor_acionamento() RETURNS trigger LANGUAGE plpgsql AS $
BEGIN
  IF TG_OP = 'INSERT' THEN
    NEW.acionado_em := now();
    NEW.retorno_em := NULL; NEW.retorno_registrado_em := NULL;   -- nasce sempre sem retorno
  ELSE
    NEW.acionado_em := OLD.acionado_em;
    IF OLD.retorno_registrado_em IS NOT NULL THEN               -- retorno já registrado: não muda mais
      NEW.retorno_em := OLD.retorno_em; NEW.retorno_registrado_em := OLD.retorno_registrado_em;
      NEW.retorno_justificativa := OLD.retorno_justificativa; NEW.resolveu_primeiro_retorno := OLD.resolveu_primeiro_retorno;
      NEW.retorno_obs := OLD.retorno_obs;
    ELSIF NEW.retorno_registrado_em IS NOT NULL THEN
      NEW.retorno_registrado_em := now();
      IF NEW.retorno_em IS NULL THEN NEW.retorno_em := NEW.retorno_registrado_em; END IF;
      IF NEW.retorno_em < NEW.acionado_em THEN NEW.retorno_em := NEW.acionado_em; END IF;
      IF NEW.retorno_em > NEW.retorno_registrado_em THEN NEW.retorno_em := NEW.retorno_registrado_em; END IF;
    END IF;
  END IF;
  RETURN NEW;
END $;
DROP TRIGGER IF EXISTS cme_hora_servidor ON public.cme_acionamentos;
CREATE TRIGGER cme_hora_servidor BEFORE INSERT OR UPDATE ON public.cme_acionamentos
  FOR EACH ROW EXECUTE FUNCTION public.cme_hora_servidor_acionamento();

-- Quem encerrou cada etapa (coluna nova e opcional)
ALTER TABLE public.cme_etapas ADD COLUMN IF NOT EXISTS encerrado_por text;
-- Para desfazer só este bloco: DROP TABLE public.cme_acionamentos; DROP FUNCTION public.cme_hora_servidor_acionamento();
--   ALTER TABLE public.cme_etapas DROP COLUMN encerrado_por;

-- Faz a API REST enxergar tudo na hora (o Supabase costuma recarregar sozinho; isto só garante).
NOTIFY pgrst, 'reload schema';
