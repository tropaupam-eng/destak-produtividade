# Mudanças feitas pelo Gabriel neste repo — registro para quem (ou qual IA) vier depois

> O Gabriel é colaborador aqui. Este arquivo existe para que nenhuma mudança dele chegue sem
> explicação: o que foi tocado, por quê, como desfazer e o que ficou pendente.
> **Regra:** toda mudança entra aqui, no mesmo commit, com uma entrada no TOPO.
> Commits do Gabriel começam com "Gabriel:". Autor no Git: Gabriel (armazem@destakprime.com).
> `git log --author=armazem@destakprime.com` traz o mesmo em bruto.
> O registro do Rafael é outro arquivo: `MUDANCAS-DO-RAFAEL.md`.

## Formato de cada entrada

    ## AAAA-MM-DD, Gabriel: <o que mudou, uma linha>
    Onde: arquivo/função/tabela. Por quê.
    Como desfazer: <commit a reverter ou SQL inverso>.
    Pendente/risco: <se houver>.

Mudou dado no Supabase? Registre também: tabela, chave e valor anterior (a linha original
fica salva antes do UPDATE/DELETE).

Se algo quebrar: registrar aqui o erro, a data, o commit culpado e o `git revert` proposto.

---

## 2026-12-28, Gabriel: CME: escolha da resposta nas perguntas do fluxo (forma de pagamento e demais) — v4.89.447
Onde: `index.html`, `_cmeAgilConfirmacao`, `cmeAgilConfirmar`, `_cmeCaminho`, `_cmeAgilMapaLista`, `_cmeFxSvg`, `_cmeAgilMapaHtml`. Toda pergunta dos fluxos (M01 forma de pagamento; M03, M04, M05, M06, M11, M13, M15) ganha botões no chamado; depois da escolha, o ramo não escolhido fica apagado, os tempos a registrar são só os do caminho e a escolha aparece com hora e nome. Dá para mudar (fica o registro anterior como histórico, por causa da trava do banco). O quadro "Escolha e registre aqui" passou para cima do fluxograma. Antes só o M03 (mercadoria encontrada?) tinha botões. Usa `cme_acionamentos`, sem mudar tabelas.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: escolher não abre sozinho o Fluxo de Devolução (o modo ágil não avança etapas); as escolhas são gravadas no banco de verdade, mesmo testando no local.

## 2026-12-28, Gabriel: CME: fluxos M01, M03 e M04 ajustados conforme o PDF "Fluxos_motivos_todos final" — v4.89.446
Onde: `index.html`, `_CME_FLUXOS`, `_CME_MEDIR`, `_CME_MEDIR_SETOR`, `_cmeOrdem`/`_cmeNumMostra`. Só 4 páginas do PDF mudaram em relação ao de 02/12 (M05 só no título). M01: boleto agora passa por Auxiliar de Devolução → Comercial refatura → Assistente de Expedição → Setor Fiscal → nota e boleto ao cliente. M03: abatimento/boleto virou uma etapa; no boleto com divergência entram Comercial, Assistente, Fiscal e envio do boleto; a nota de devolução é pedida pelo Auxiliar de Devolução (antes "A definir"). M04: revisão da carga, armazém/CFTV e negociação com o cliente em paralelo, e a decisão "cliente fica com a mercadoria?" vale também para inversão não confirmada. "Assistente de Distribuição" passou a "Assistente de Expedição". Passos antigos ficam como `legado` (histórico e chamados em andamento); os novos têm número novo e `ordem` define a exibição. Também corrigido um defeito antigo do fluxograma: os rótulos das saídas apareciam como "$1 confirmada" em vez de "Sim confirmada".
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: o fluxo é linear, então o "em paralelo" do M04 aparece como passo seguinte, com o aviso no texto. Chamados abertos com este fluxo nas etapas 2 continuam normais.

## 2026-12-21, Gabriel: CME: cada chamado mostra o nome de quem abriu — v4.89.444
Onde: `index.html`, `_cmeCardHtml` (linha "Aberto ..." do cartão do chamado): "Aberto 03/12, 11:07 por NOME (há 17 dias)". O nome vem de `cme_chamados.aberto_por`, que já era gravado ao abrir (usuário logado no chamado manual; quem registrou a ocorrência nos chamados automáticos); nada novo no banco. Só leitura.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: nos chamados que vieram de ocorrência, "quem abriu" é quem registrou a ocorrência; chamado sem `aberto_por` mostra a linha como antes.

## v4.89.443 — CME: botão "Excluir" chamado (só administrador)
- Cada card da CME ganha o botão "🗑 Excluir", visível só para `USUARIO_LOGADO.perfil === 'admin'` (`_cmeEhAdmin`). Pede confirmação com número, pedido, motivo e status; apaga acionamentos, tentativas, etapas e por fim o chamado (função `cmeExcluirChamado`). Exige que o banco confirme a exclusão do chamado; se falhar, mostra o motivo.
- Cada exclusão (ok ou falha) fica no log de uso (`cme_log_uso`, acao `excluir_chamado`) com usuário, número, pedido, motivo e status.
Como desfazer: `git revert` do commit v4.89.443. Chamados já excluídos não voltam.
Pendente/risco: a trava é só na tela. O banco aceita DELETE de qualquer sessão (anon key), então não é proteção contra quem chamar a API direto; para travar de verdade seria preciso regra no banco (Daniel). Não foi testado no banco real (só na simulação).


## v4.89.442 — CME: M01 (forma de pagamento) corrigido e fluxo desenhado como fluxograma (M01 e M04)
- M01 Alteração da forma de pagamento, caminho do boleto: a CME aciona o **Financeiro** (antes Comercial) e o **Setor Fiscal** devolve o novo boleto à CME. Trechos de tempo (laranja) continuam: boleto (pedido ao Financeiro, boleto volta do Fiscal) e cartão (pedido ao Financeiro, link volta). Config em `_CME_MEDIR.M01`.
- M01 PIX e dinheiro como no desenho do fluxo: PIX volta a ter "Receber do cliente o comprovante" (motorista); "Recolher o pagamento em dinheiro" passa a ser do motorista; o passo antigo da CME ficou como legado (chamados abertos continuam legíveis).
- Fluxo do chamado desenhado como fluxograma (caixas com rodapé do responsável, losangos de decisão, setas rotuladas, Fim recebendo setas por topo/esquerda/base) só para M01 e M04. Lista em `_CME_FLUXOGRAMA`; os demais motivos seguem na lista de passos. Layout automático (`_cmeFxLayout`, `_cmeFxSvg`), sem SQL novo. Losango do M01 usa texto curto ("Forma de pagamento desejada?") via campo `curto`.
Como desfazer: `git revert` do commit v4.89.442.
Pendente/risco: M11 e M13 ainda têm uma seta cruzando a caixa "Fluxo de Devolução" no desenho (corrigir antes de ligar esses motivos ao fluxograma). Um chamado M01 de boleto aberto antes desta mudança, com "Solicitei" ao Comercial, deixa de mostrar esse tempo no quadro (o dado continua no banco).


## v4.89.441 — CME: confirmação "mercadoria encontrada?" (M03) e aviso de relógio mais confiável
- M03 Falta de mercadoria, passo 4 ("A mercadoria foi encontrada?"): botões "Sim, encontrada" / "Não encontrada" no fluxo de consulta. Sem tempo e sem travar o chamado; mostra quem confirmou e a hora. Fica em `cme_acionamentos` (setor 'motorista', resposta em `retorno_obs.conf`, retorno gravado na hora). Config em `_CME_CONFIRMAR`.
- Aviso "relógio do computador adiantado/atrasado" (CME): agora mede 3 vezes e só avisa se as 3 concordarem e a diferença passar de 5 min. Antes, uma única medida ruim gerava o aviso (visto com 30 min, sendo o real ~1 min 45 s). A correção dos horários usa a medida mais rápida, ou a mediana se discordarem.
Como desfazer: `git revert` do commit v4.89.441.
Pendente/risco: ao montar o painel de tempos por setor, excluir o setor 'motorista' (as confirmações têm duração zero e puxariam a mediana). Duas pessoas tocando "Solicitei" no mesmo setor ao mesmo tempo ainda podem criar dois pedidos (sem bloqueio).


## v4.89.440 — CME: registro de tempo de retorno dos setores e novo fluxo M03
- Chamado do CME (Distribuição › CME): o fluxo do motivo aparece completo, só para consulta. Passos sem botão; o chamado não avança mais etapa por etapa.
- Em laranja ficam os passos em que a CME pede algo a um setor e espera o retorno. Botão "Solicitei" grava a hora do pedido (hora do servidor); a CME digita a hora do retorno à CME e salva. Quadro fica verde quando salvo. Trechos medidos por motivo em `_CME_MEDIR` (M10 e M08 sem tempo; M03: Armazém+CFTV e Comercial/refaturamento).
- Encerrar chamado: "Como terminou" começa em "Em andamento" (botão desativado); só encerra com "Resolvido" ou "Sem solução". Observação opcional. Não encerra se houver "Solicitei" sem retorno salvo.
- M03 Falta de mercadoria redesenhado conforme o novo fluxo (passos antigos ficam como `legado` para os chamados abertos continuarem legíveis); M16 ganhou o passo "Supervisor realizou a tratativa e retornou à CME".
- Dados: usa as tabelas que já existem (`cme_acionamentos`: acionado_em = pedido, retorno_em = retorno digitado, retorno_obs guarda {passo, fluxo}). Nenhum SQL novo.
Como desfazer: `git revert` do commit v4.89.430.
Pendente/risco: o retorno não pode ser corrigido depois de salvo (o banco trava a linha); não há painel de mediana/P90 por setor ainda; telefones dos setores (CME › Setores) estão vazios, então o WhatsApp não é usado neste modo.


## 2026-12-14, Gabriel: Absenteísmo: novo status "Suspensão" no quadro Lançar status — v4.89.435
Onde: `index.html`. Chip "Suspensão" no quadro `modal-abs-status` (vale para Abs. Expedição, Abs. Recebimento/Armaz. e Distribuição, que usam o mesmo quadro); `_absStatusCor.suspensao` (cor laranja, rótulo, ícone) para lista/calendário/quadro semanal; `selecionarStatusMs` esconde "Presente" com Suspensão; o lançamento em massa de presença não sobrescreve suspensão; quem está suspenso hoje não volta à lista de "sem lançamento"; selo "Suspenso" no nome na tela do Armazém; cor/ícone na tabela de Distribuição. Grava `absenteismo.status = 'suspensao'`, um dia por lançamento (mesmo caminho de Falta/Folga).
Como desfazer: `git revert` do commit desta entrada (lançamentos já gravados com status suspensao ficam no banco, sem cor/rótulo).
Pendente/risco: Suspensão NÃO entra na taxa de absenteísmo (nem no numerador nem no denominador), como Folga e Férias; a taxa continua (faltas + atestados) ÷ (presentes + faltas + atestados). Se o banco tiver regra que restrinja os valores de `status`, o primeiro lançamento dará erro; nesse caso é preciso liberar o valor no Supabase. Lançamento de suspensão com vários dias ainda é um dia por vez.

## v4.89.429 — Cortes/Trocas ERP: lista filtrada, detalhes do pedido e rota certa
- Aba Cortes/Trocas ERP: a lista agora segue o mês e a rota do topo (antes mostrava os 500 mais recentes de qualquer mês/rota). Uma linha por pedido, só com alteração depois de entrar em RO — mesma regra do resumo. Os botões (Todos/Cortes/Removidos/Adicionados/Restaurados) e o selo da aba batem com os cards.
- Clicar no pedido abre os detalhes: situação no ERP, entrada em RO, carga, rota, valor, data do pedido, motivo do corte (se registrado) e os itens alterados com quantidade antes → depois.
- Com um tipo escolhido no filtro, a linha e os detalhes mostram só os itens daquele tipo.
- Item novo aparece como "0 → 120" (antes aparecia um traço).
- Correção do filtro de rota: a rota vem da carga do pedido (antes usava a base operacional, vazia para a maioria; rotas como CAPIM GROSSO e ARARIPINA davam 0).
- Leitura mais segura: ordem estável, nova tentativa se o banco estourar o tempo, e o cálculo do mês é guardado por 1 minuto.


## v4.89.428 — Resumo de alterados após o RO: filtro de rota e correções
- Aba Cortes/Trocas ERP: o resumo (pedidos alterados, entraram em RO e %) agora respeita também o filtro de rota do topo do Histórico de Rotas.
- Correção: a leitura dos dados podia repetir ou pular pedidos (muitos registros com o mesmo horário). Agora a ordem é estável.
- Correção: se a leitura falhar, aparece o erro em vez de um número menor que o real.
- Filtro de unidade/rota: o pedido entra se qualquer linha da base bater com o filtro.
- O cálculo fica guardado por 1 minuto, então a tela abre mais rápido.


## v4.89.427 — Histórico de Rotas abre no mês atual
- Ao abrir o Histórico de Rotas, o filtro de mês do topo começa no mês atual (antes vinha em "Todos os meses"). Dá para trocar o mês ou voltar a "Todos os meses" quando quiser.
- O resumo de pedidos alterados depois do RO (aba Cortes/Trocas ERP) acompanha esse filtro.


## v4.89.426 — Pedidos alterados depois do Romaneio (RO)
- Histórico de Rotas › Cortes/Trocas ERP: no topo agora aparece quantos pedidos foram alterados depois de entrar em RO, quantos entraram em RO no mês e a %, com um card por tipo (Corte, Removido, Adicionado, Restaurado). Segue o filtro de mês do topo da tela; em "Todos os meses" mostra o mês atual.
- Indicadores › Pedidos & Rotas: novo bloco "Alterados após o Romaneio", com o mesmo resumo e a lista dos pedidos alterados (cliente, hora do RO, itens e quantidades antes → depois). Respeita mês e unidade do topo.
- Só conta alteração feita DEPOIS do pedido entrar em RO; edição do comercial antes do RO não entra. Sem agrupamento por vendedor (quem altera é o comercial).


## 2026-12-07, Gabriel: CME: botão selecionado dos filtros bem destacado — v4.89.425
Onde: `index.html`, CSS `#page-cme .cme-seg.on` (e `.cme-seg.on b`). Por quê: pedido do Gabriel (2026-12-07): às vezes nem parecia que o filtro estava selecionado.
O botão selecionado fica azul cheio, com texto branco em negrito, um "✓" na frente, o número em um selo claro e um brilho em volta. Vale para todos os botões de seleção da CME (Abertos/Encerrados/Todos, Hoje/Ontem e Situação). Os não selecionados continuam discretos.
Só visual: nada é gravado e não precisa de SQL.
Como desfazer: reverter este commit.
Pendente/risco: nenhum novo.


## 2026-12-07, Gabriel: CME: a lista abre em "Abertos · Hoje" — v4.89.424
Onde: `index.html`, aba CME: `cmeAbrirPagina` (zera os filtros ao entrar), novo `_cmeDiaAtivo`, `cmeDia` e o aviso em `cmeRender`. Por quê: pedido do Gabriel (2026-12-07): ao chegar na página, iniciar com o filtro "aberto hoje"; se nada for escolhido, continua em hoje.
Ao entrar na CME: aba Abertos, dia Hoje, sem setor, situação nem busca. Na aba Abertos, sem dia nem período escolhido vale Hoje (clicar de novo em Hoje ou em Ontem volta para Hoje). Nas abas Encerrados e Todos o padrão continua sendo todos os dias.
Para não esconder chamado parado: se houver chamados abertos de dias anteriores, aparece o aviso "Há N chamado(s) aberto(s) de dias anteriores que não aparecem aqui" com o botão "Ver todos os dias" (único jeito de ver todos de uma vez; "✕ Limpar" volta a Hoje). Escolher Ontem ou um período também mostra os antigos.
Só tela: nada é gravado e não precisa de SQL.
Como desfazer: reverter este commit.
Pendente/risco: o indicador "Em aberto" do topo conta todos os abertos, enquanto a lista começa só com os de hoje; o aviso existe para explicar a diferença.


## 2026-12-04, Gabriel: CME: campos de período separados dos botões Hoje/Ontem — v4.89.423
Onde: `index.html`, aba CME: faixa de dias em `cmeRender` e CSS `.cme-periodo`. Por quê: pedido do Gabriel (2026-12-04): separar mais a data inicial e a final, para não confundir.
Os campos ficam numa caixa com borda tracejada, com o título "OU ESCOLHA UM PERÍODO" e os rótulos "Data inicial" e "Data final" (antes "De" e "Até"). Funcionamento igual ao da v4.89.422.
Só tela: nada é gravado e não precisa de SQL.
Como desfazer: reverter este commit.
Pendente/risco: nenhum novo.


## 2026-12-04, Gabriel: CME: faixa de dias simplificada (Hoje, Ontem e período De/Até) — v4.89.422
Onde: `index.html`, aba CME: `_cmeDiaOk`, novos `cmeDia` e `cmeDiaPeriodo`, e a faixa em `cmeRender`. Por quê: pedido do Gabriel (2026-12-04): deixar só Hoje, Ontem e campos de data inicial e final.
Saíram "Todos os dias", o botão do dia de 2 dias atrás e "Antes de ...". Ficaram Hoje e Ontem (com a quantidade de cada um) e os campos "De" e "Até". Clicar de novo em Hoje/Ontem desmarca; escolher um período desmarca Hoje/Ontem; "✕ Limpar" aparece quando há filtro. Pode preencher só "De" (daquele dia em diante) ou só "Até" (até aquele dia); se De for maior que Até, os dois trocam de lugar. Em Encerrados a faixa continua valendo pelo dia do encerramento.
Só tela: nada é gravado e não precisa de SQL.
Como desfazer: reverter este commit.
Pendente/risco: nenhum novo.


## 2026-12-04, Gabriel: CME: histórico dos chamados encerrados, por dia de encerramento — v4.89.421
Onde: `index.html`, aba CME: `cmeCarregar` (período dos encerrados agora é escolhido), novo `cmeHist`, `_cmeDiaRef`, `cmeFiltro` e `cmeRender`. Por quê: pedido do Gabriel (2026-12-04): ver também o histórico dos chamados já fechados.
Em "Encerrados" (e "Todos") aparece o seletor "Encerrados: últimos 30 dias / 90 dias / 6 meses / todo o histórico" (antes era fixo em 30 dias, 500 chamados). Em "Encerrados" a faixa de dias passa a se chamar "Encerrado em:" e filtra pelo dia do encerramento (nas outras abas continua sendo o dia da abertura). A faixa "Situação" some nessa aba, porque vale só para chamados abertos.
Só leitura/tela: nada é gravado e não precisa de SQL.
Como desfazer: reverter este commit.
Pendente/risco: "todo o histórico" carrega até 3.000 encerrados de uma vez e consulta etapas e acionamentos de cada um; hoje são 5 encerrados, mas com milhares pode ficar lento. Se isso acontecer, o próximo passo é carregar só o dia escolhido.


## 2026-12-04, Gabriel: CME: filtro por dia e por situação na lista de chamados — v4.89.420
Onde: `index.html`, aba CME (Distribuição): estado `_CME.diaF`/`_CME.sitF`, funções `_cmeDiaOk`, `_cmeSitOk`, `_cmeDiasAtras`, `_cmeFiltrados(ignorar)` e `cmeRender` (duas faixas novas abaixo da busca) mais um pouco de CSS. Por quê: pedido do Gabriel (2026-12-04): as operadoras da CME precisam ver os chamados em aberto em cada dia para entender cada situação.
"Aberto em": Todos os dias, Hoje, Ontem, 2 dias atrás, "Antes de" essa data, ou um dia escolhido no calendário. O dia é o da abertura do chamado (horário da Bahia). "Situação": Todas, Sem nenhuma tentativa, Retorno atrasado, Parados +24h. Cada botão mostra quantos chamados traria, já combinado com Abertos/Encerrados, setor e busca.
Só leitura/tela: nada é gravado e não precisa de SQL.
Como desfazer: reverter este commit.
Pendente/risco: o dia vale pela abertura do chamado; um chamado aberto na segunda e ainda aberto na quinta aparece em "Antes de ..." (ou na segunda, escolhendo o dia). Se a operadora precisar do dia da última atividade, é outro filtro.


## 2026-12-04, Gabriel: Despesas do Armazém: "Alimentação" e "Almoço/Lanche" viram uma categoria só — v4.89.419
Onde: `index.html`, funções novas `_despNomeUnico` e `_despTiposUnicos` (antes de `renderReceitasArmazem`) e seus usos: lista de tipos do formulário "Lançar Despesa", filtro de tipo, tabela, exportação e `_caCatNome` (composição do Custo Armazém). Por quê: pedido do Gabriel (2026-12-04). Nome único: Alimentação.
A lista de categorias passa a mostrar só "Alimentação" (a "Almoço/Lanche" fica escondida). Os 28 lançamentos antigos de Almoço/Lanche (ago a nov) e os 7 de Alimentação (jan a jul) aparecem juntos como Alimentação, no filtro, na tabela, na exportação e no Custo Armazém.
Nada foi alterado no banco: os lançamentos antigos continuam gravados como "Almoço/Lanche"; a categoria "Almoço/Lanche" continua cadastrada em `tipos_despesa`, só não aparece.
Como desfazer: reverter este commit.
Pendente/risco: quem consultar `despesas_armazem` direto no Supabase ainda vê os dois nomes. Se quiser unificar também no banco, é um UPDATE e a desativação do tipo (precisa de SQL).


## 2026-12-04, Gabriel: Absenteísmo Expedição: fevereiro e maio passam a usar o resultado da planilha — v4.89.418
Onde: `index.html`, nova constante `_ABS_EXP_PLANILHA` e começo de `_calcularAbsenteismoArmazem`. Por quê: pedido do Gabriel (2026-12-04). Em fev e mai o Cronos mostrava 0,00% porque quem faltou não estava cadastrado como Expedição em `conferentes` (ou nem estava lá) e, em maio, os registros do banco diferem da planilha. Fonte: planilha "Absenteísmo - CD 2026" (responsável Marivaldo Armindo).
Fevereiro: 10 faltas + 2 atestados em 678 dias = 1,77%. Maio: 3 faltas + 7 atestados em 1.070 dias = 0,93%. Acumulado do ano na Expedição passa de 1,57% para 1,68%.
Vale só na visão Expedição (sem filtro de tipo/nome) e na unidade CD (ou sem unidade). Armazém geral, Recebimento e as demais áreas não mudam. Nada foi gravado no banco.
Nesses 2 meses a lista por pessoa mostra "OCORRÊNCIA DA PLANILHA nn" (sem nome); o gráfico de dia da semana usa as datas da planilha.
Como desfazer: apagar `_ABS_EXP_PLANILHA` e o bloco `_planilhaExp` no começo de `_calcularAbsenteismoArmazem`, ou reverter este commit.
Pendente/risco: é um valor fixo no código, não acompanha lançamentos novos desses 2 meses. A causa de fundo (pessoas fora de Conferentes ou sem área) continua; vale cadastrar a área para os meses seguintes.


## 2026-12-03, Gabriel: CME: fluxos terminam no último passo interno (sem checar chegada/entrega do motorista) — v4.89.417
Onde: `index.html`, `_CME_FLUXOS`. Por quê: pedido do Gabriel (2026-12-03): a CME não tem como confirmar a chegada do motorista; o fim da devolução é o Supervisor de Seguros emitir o manifesto.
DEV: termina no passo 5 (manifesto). Saíram 6 (informar Aux. Devolução), 7 (motorista retorna ao CD), 8 (lançar no sistema).
M01: PIX termina em "Enviar a chave PIX" (saiu "Receber comprovante"); Dinheiro vai para o passo novo 11 "Orientar o motorista a recolher o pagamento em dinheiro" (saiu "Recolher o pagamento").
M03: "Sim, encontrada" encerra (saiu "Entregar a mercadoria"). M11: "Sim, houve retorno" encerra (saiu "Realizar a entrega"). M13: "Sim, atendeu" encerra (saiu "Realizar a entrega") e "Não atendeu" vai direto a "Gerar devolução" (saiu "Seguir com a entrega").
Os passos tirados ficam no código marcados `legado:true`, sem nenhum caminho até eles, para chamados antigos continuarem mostrando o texto no histórico.
Como desfazer: reverter este commit.
Pendente/risco: M01 ganhou o passo 11 (não existia). Chamado aberto parado num passo legado ainda abre normalmente (hoje só há 1 etapa aberta com número 8 e sem fluxo; não é passo de fluxo tirado).


## 2026-12-03, Gabriel: CME: campo do horário do retorno já aparece preenchido — v4.89.415
Onde: `index.html`, `_cmeAcionamentosHtml` e `cmeAreaRetornou` (tirado o botão "Foi antes? Informar horário"). Por quê: pedido do Gabriel (2026-12-03): o campo com o horário já deve estar na tela.
O campo vem com a hora de agora. Se a CME não mexer, o retorno vale a hora do clique; se mudar, vale o horário digitado.
Como desfazer: reverter este commit.
Pendente/risco: nenhum novo.


## 2026-12-03, Gabriel: CME: "Área retornou" com a hora de agora e sem "Resolveu no 1º retorno" — v4.89.414
Onde: `index.html` (`_cmeAcionamentosHtml`, `cmeAreaRetornou`, novo `cmeRetornoAlterar`) e `supabase/migrations/20261202_cme_confiabilidade.sql` (tirada a trava `cme_acion_retorno_completo`). Por quê: pedido do Gabriel (2026-12-03). "Acionei" já grava a hora; agora "Área retornou" também grava a hora de agora (do computador) com um clique.
O campo de horário do retorno continua, mas escondido atrás de "Foi antes? Informar horário" e opcional (vazio = agora). "Resolveu no primeiro retorno?" e a justificativa de 15 min saíram da tela.
Como desfazer: reverter este commit.
Pendente/risco: as colunas `resolveu_primeiro_retorno` e `retorno_justificativa` ficam sem uso (vazias). O SQL ainda não foi rodado em lugar nenhum, então não há nada a corrigir no banco.


## 2026-12-03, Gabriel: CME: "Área retornou" sem o campo "O que a área respondeu" — v4.89.413
Onde: `index.html`, `_cmeAcionamentosHtml` (campo tirado da tela) e `cmeAreaRetornou` (não valida nem manda mais o texto). Por quê: pedido do Gabriel (2026-12-03): é só um checklist, não precisa de tanto campo. Primeiro item de uma série que ele vai apontando.
Continua no "Área retornou": horário real do retorno (já preenchido), "Resolveu no primeiro retorno?" (Sim/Não, obrigatório) e a justificativa só se o retorno foi mais de 15 min atrás.
Como desfazer: reverter este commit.
Pendente/risco: a coluna `retorno_obs` da tabela `cme_acionamentos` fica sem uso (vazia; não atrapalha). O resumo ainda mostra o texto se existir.


## 2026-12-03, Gabriel: CME: some a confirmação das decisões e a do pedido não encontrado; fica só a de chamado repetido — v4.89.412
Onde: `index.html`, `cmeFluxoDecisao` (clicar na opção Sim/Não etc. grava direto, sem janela) e `cmeSalvarNovo` (pedido que não existe na base abre o chamado sem perguntar). A janela de confirmação em destaque (`_cmeConfirmar`) continua só para "Já existe chamado aberto para este pedido". Por quê: pedido do Gabriel (2026-12-03): as confirmações das decisões e do pedido não encontrado atrapalhavam.
Como desfazer: reverter este commit (volta a perguntar nos dois casos).
Pendente/risco: sem a pergunta, um clique errado numa decisão não tem volta (a etapa não retorna); pedido digitado errado vira chamado sem cliente nem carga. Nada no banco.


## 2026-12-03, Gabriel: CME: confirmações em destaque, descrição opcional e "Motorista acionou" só com um OK — v4.89.411
Onde: `index.html`, bloco CME: novo `_cmeConfirmar` (janela grande de confirmação, com a resposta escolhida em destaque; CSS `.cme-conf*`), usado em `cmeFluxoDecisao` (decisões Sim/Não), no pedido não encontrado e no chamado repetido de `cmeSalvarNovo` (antes eram `confirm()` simples do navegador); descrição do Novo chamado deixa de ser obrigatória (`cmeSalvarNovo` e rótulo); `_cmeCampoAcionouHtml`, `cmeAcionouAlterar` e `_cmeLerAcionou`: o campo "Motorista acionou a CME às" vira a linha "✓ Motorista acionou a CME agora (HH:MM)" com o botão "Foi antes? Mudar horário"; só abre o campo de hora (e a justificativa acima de 15 min) se a CME clicar nesse botão, e quando não mexe vale a hora do momento de salvar (não a de quando a janela foi aberta).
Por quê: pedido do Gabriel (2026-12-03): a descrição não precisa ser obrigatória; a CME só deve dar o OK no horário; as confirmações têm que chamar mais a atenção. A janela começa com o foco em "Voltar" (Enter sem querer não confirma), Esc ou clicar fora também voltam, e ficou protegida do estilo automático de cartão (`fk-auto`).
Como desfazer: reverter este commit.
Pendente/risco: nada no banco. A parte do horário só aparece depois do SQL 20261202 (como antes).


## 2026-12-03, Gabriel: CME: devolutiva / observação volta a ser OPCIONAL — v4.89.410
Onde: `index.html`, `_cmeFaltaParaConcluir` (tirou a regra de "5 letras ou anexo" e a de "motivo ao encerrar a espera do cliente antes do prazo") e o rótulo do campo "Devolutiva / observação", que agora diz "(opcional)". Por quê: pedido do Gabriel (2026-12-03): a devolutiva não pode ser obrigatória; a regra tinha entrado na v4.89.408.
Continua obrigatório: print/foto nas etapas "Solicitar evidência" (M06, M12, M15, M16); "Acionei" e "Área retornou" (com horário, "resolveu no 1º retorno?" e a resposta da área) nos passos que mandam acionar uma área, depois do SQL; confirmação nas decisões; descrição do Novo chamado (10 letras); texto de 10 letras ao encerrar/encaminhar no modo livre.
Como desfazer: reverter este commit (volta a exigir a devolutiva).
Pendente/risco: sem a devolutiva, a etapa comum não deixa nenhum texto de prova; a prova de que aconteceu fica só no "Acionei/Área retornou" e nas evidências. Banco: nada alterado.


## 2026-12-03, Gabriel: CME: trava de acionamento por área ("Acionei" e "Área retornou"), aviso de relógio errado e quem encerrou a etapa — v4.89.409
Onde: `index.html`, bloco CME: `_cmeAcionamentosHtml`, `cmeAcionei`, `cmeAreaRetornou`, `_cmeAreasPendentes`, `_cmeAcionResumoHtml`, `_cmeFaltaParaConcluir` (agora também checa as áreas), `cmeCarregar` (lê `cme_acionamentos`), `_cmeCalibrarRelogio`, `_cmeNow`, `_cmeAvisoRelogio` e todos os `Date.now()` do bloco CME (viraram `_cmeNow()`, o relógio corrigido pelo servidor); CSS `.cme-acionar-box` (rótulos legíveis) e `.cme-btn[disabled]`. Migração: bloco 1.5 do `supabase/migrations/20261202_cme_confiabilidade.sql` (tabela NOVA `cme_acionamentos`, gatilho `cme_hora_servidor_acionamento`, coluna nova `cme_etapas.encerrado_por`).
O que trava (só depois que o SQL for rodado; antes disso a tela fica como era):
- Passos que mandam acionar uma área (têm "Acionar X"): o botão "Concluir esta etapa" fica desabilitado até a CME clicar em "📞 Acionei X" (hora do servidor) e depois em "✓ Área retornou" para CADA área (M03 passo 9 e M17 passo 2 têm duas).
- "Área retornou" exige: horário real do retorno (já vem com a hora de agora; não pode ser antes do acionamento nem no futuro), "Resolveu no primeiro retorno?" Sim/Não, e a resposta da área (5 letras) ou print/foto anexado; se o retorno ficou mais de 15 min para trás, exige justificativa.
- O banco corrige o horário do retorno (nunca antes do acionamento nem depois do registro) e, depois de registrado, o retorno não muda mais pela tela.
- Aviso no topo do CME se o relógio do computador difere mais de 2 min do servidor; a tela passa a usar o relógio corrigido no cronômetro, no "Motorista acionou às" e no horário do retorno.
- Cada etapa encerrada grava quem a encerrou (`encerrado_por`).
Por quê: pedido do Gabriel (2026-12-03): estava dando para passar pelas etapas só clicando. Isso é o item 2.2 do plano (acionado/retorno por área), feito com tabela própria em vez de colunas em `cme_etapas` para suportar 2 áreas na mesma etapa.
Como desfazer: reverter este commit; no banco, o SQL inverso está no fim do bloco 1.5 (apaga a tabela nova; não mexe em chamados nem etapas).
Pendente/risco: mais cliques por etapa de acionamento (3 a 5 campos); validar com a CME de verdade. `tipo_espera` e views de análise (Fase 3) ainda não leem `cme_acionamentos`. Banco: nenhuma linha alterada; só estrutura nova quando o SQL for rodado (tabela vazia).


## 2026-12-03, Gabriel: CME: travas contra "ir só clicando" (observação obrigatória, evidência, confirmações) — v4.89.408
Onde: `index.html`, bloco CME: `_cmeFaltaParaConcluir`, `_cmeExigeEvid`, `cmeFluxoConcluir`, `cmeFluxoDecisao`, `cmeSalvarNovo`, `cmeEncerrar`, `cmeEncaminhar` e os textos do formulário do passo ativo. Por quê: dava para concluir cada etapa do Padrão sem escrever nada, então o registro não provava que o passo aconteceu.
O que trava agora (nada disso precisa de SQL):
- Concluir etapa: exige devolutiva de pelo menos 5 letras OU um print/foto anexado.
- Etapas "Solicitar evidência ao motorista" (M06, M12, M15, M16): sem print/foto anexado não conclui.
- Etapa de espera do cliente (M11 e M13) encerrada antes do prazo: exige explicar o motivo (10 letras).
- Decisão (Sim/Não etc.): pergunta "Confirma a resposta X?" antes de gravar, porque a etapa não volta.
- Novo chamado: descrição de pelo menos 10 letras; avisa se o pedido não existe na base (sem cliente/carga) e pergunta se quer abrir mesmo assim; avisa se já existe chamado aberto para o mesmo pedido.
- Modo livre: encerrar e encaminhar exigem texto de pelo menos 10 letras.
Como desfazer: reverter este commit.
Pendente/risco: mais cliques por etapa (é o objetivo); se a CME achar pesado, os limites de letras (`_CME_MIN_OBS`, `_CME_MIN_OBS_ANTES`) e a lista de travas podem ser afrouxados. O texto mínimo não prova que o conteúdo é verdadeiro, só impede o "vazio".
Banco: nenhuma linha nem estrutura alterada.


## 2026-12-02, Gabriel: CME: "onde o setor atua" (CD / Rota / Apoio / CME) e tipo de espera de cada etapa — v4.89.407
Onde: `index.html`, bloco CME: constantes `_CME_LOCAIS`, `_CME_LOCAL_PADRAO`, funções `_cmeLocalDe`, `_cmeTipoEspera`, `_cmeLocalSelectHtml`; janela Setores ganhou a coluna "Onde atua?" (lista CD / Rota / Apoio / CME) e `cmeSalvarSetores` grava `local` só nas linhas que mudaram; as 3 etapas do Padrão que são espera do cliente (M11 passos 1 e 3, M13 passo 3) ganharam `espera:'CLIENTE'` e mostram o aviso "Espera do cliente: esse tempo não conta para nenhum setor"; toda etapa nova grava `tipo_espera` (CLIENTE nessas, CME nos passos da própria CME, SETOR nos demais e no modo livre). Migração: bloco 1.4 do `supabase/migrations/20261202_cme_confiabilidade.sql` (colunas `cme_setores.local` e `cme_etapas.tipo_espera`, com valores iniciais só onde está vazio: CD = armazem, cftv, fiscal, sup_seguros, aux_devolucao, distribuicao; APOIO = comercial, financeiro, vendedor, andersson).
Motorista, Cliente (Rota) e CME (CME) não são linhas de `cme_setores`: a tela usa esse padrão direto. Logística, Mercado e Qualidade ficam sem local até alguém escolher (o pedido não os cita).
Compatibilidade: só aparece e só grava depois que o SQL for rodado; etapas antigas ficam com `tipo_espera` vazio (a análise deve tratar vazio como SETOR).
Como desfazer: reverter este commit; no banco, o SQL inverso está no fim do bloco 1.4.
Pendente/risco: a soma do tempo por CD / rota / apoio / CME / espera do cliente só sai quando as views da Fase 3 existirem (hoje os dados passam a ser gravados). Banco: nenhuma linha alterada pelo código; o SQL preenche `local` nas linhas de `cme_setores` ainda vazias.


## 2026-12-02, Gabriel: CME: "Motorista acionou a CME às" no Novo chamado (início real da ocorrência) — v4.89.406
Onde: `index.html`, `cmeNovoChamado` (campo novo, com a hora de agora, que pode voltar até 12 h), `_cmeCampoAcionouHtml`, `_cmeLerAcionou`, `cmeAcionouMudou`, `cmeSalvarNovo` (valida e grava) e o cartão (linha "Motorista acionou ... · Aberto ..."). Se a hora ficar mais de 15 min antes da abertura, aparece e passa a ser obrigatório um campo de justificativa curta. Migração: bloco 1.3 do `supabase/migrations/20261202_cme_confiabilidade.sql` (colunas `cme_chamados.motorista_acionou_em` timestamptz e `motorista_acionou_obs` text).
Por quê: dá para medir o tempo de reação da CME (`aberto_em - motorista_acionou_em`); hoje só se sabe a hora em que o operador clicou.
Compatibilidade: o campo só aparece depois que o SQL for rodado; antes disso o "Novo chamado" fica igual ao de hoje. Chamados antigos ficam com as colunas vazias.
Como desfazer: reverter este commit; no banco, o SQL inverso está no fim do bloco 1.3.
Pendente/risco: a hora do campo vem do navegador e da digitação do operador (por isso a justificativa acima de 15 min); o fuso usado é o da Bahia (-03:00).
Banco: nenhuma linha alterada.


## 2026-12-02, Gabriel: CME: "sem prazo" passa a ser vazio (não mais 10080 nem 10 min) e "Retorno atrasado" só conta etapa com prazo — v4.89.405
Onde: `index.html`, bloco CME: `_cmePrazoMin` (devolve minutos ou `null`), `_cmeVenceEm`, `_cmePrazoInfo`, `_cmeAtrasado`, `cmeAtualizarPrazos`, novos `_cmePrazoGrava`, `_cmeLerPrazoCampo`, `_cmeMigOk`; campos de prazo de "Novo chamado" (modo Outro), "Encaminhar" e "Prazo" do modo livre agora vêm VAZIOS e opcionais (antes 10 min); passos do Padrão sem prazo oficial gravam vazio (antes 10080). Só M11 (10 e 20 min) e M13 (15 min) têm prazo. Cartão sem prazo mostra "· sem prazo" e não tem cronômetro. Migração: bloco 1.2 do arquivo `supabase/migrations/20261202_cme_confiabilidade.sql` (permite `prazo_min` vazio e tira o valor padrão).
Compatibilidade: valores antigos NÃO foram alterados; 10080 continua sendo lido como "sem prazo", e chamados antigos com prazo 10 seguem contando atraso. Enquanto o SQL não for rodado, a tela ainda grava 10080 para "sem prazo" (detecta pela coluna `cme_setores.local`, que o item 1.4 cria).
Como desfazer: reverter este commit; no banco, o SQL inverso está no fim do bloco 1.2.
Pendente/risco: os 2 chamados livres que já existem com prazo de 10 min continuam podendo ficar "atrasados" (é o dado original). A conversão dos 10080 antigos para vazio será feita só em view (Fase 3), nunca no dado.
Banco: nenhuma linha alterada.


## 2026-12-02, Gabriel: CME: horários passam a ser gravados pelo servidor (migração, sem mudar a tela) — v4.89.404
Onde: arquivo NOVO `supabase/migrations/20261202_cme_confiabilidade.sql` (bloco 1.1): valor padrão `now()` em `cme_chamados.aberto_em`, `cme_etapas.iniciado_em`, `cme_tentativas.tentativa_em` e três gatilhos (`cme_hora_servidor`) que, ao criar o registro ou ao encerrar (`encerrado_em` passando de vazio para preenchido), trocam o horário mandado pelo navegador pelo `now()` do banco. Por quê: hoje o horário gravado é o relógio do PC do operador; com o relógio errado, o tempo de cada setor sai errado.
O código da tela NÃO mudou nesta etapa (ela continua mandando o horário do navegador; o gatilho o substitui depois que o SQL for rodado). Nenhum dado existente é alterado.
Quem roda o SQL: Daniel (SQL Editor do Supabase). NÃO foi rodado em produção. Os blocos 1.2, 1.3 e 1.4 entram no mesmo arquivo nos próximos commits.
Como desfazer: reverter este commit e, se o SQL já tiver sido rodado, rodar os `DROP TRIGGER`/`DROP FUNCTION` listados no fim do bloco 1.1 do arquivo (as colunas seguem com `default now()`, o que é inofensivo).
Pendente/risco: o gatilho também sobrescreve horários mandados de propósito (ex.: importar histórico); para importar, desligar o gatilho antes. A tela ainda calcula atraso com o relógio do PC (`Date.now()`), então um PC com relógio errado ainda vê o cronômetro errado, mesmo com os horários gravados certos.
Banco: nenhuma linha alterada; só valor padrão de 3 colunas + 3 gatilhos (quando o SQL for rodado).


## 2026-12-02, Gabriel: Erro Conferente: cartões lisos e da mesma cor, sem a barra lateral e sem o fundo avermelhado — v4.89.403
Onde: `index.html`, página Erro Conferente (`#page-erro-conferente`): um bloco `<style>` novo, no começo da página, que vale só para ela: `.kpi-card` e `.fk-box` ficam com `background:var(--bg-card2)`, borda `var(--border)` (inclusive a linha do topo dos 3 cartões de resumo, que tinha vermelho/amarelo/cinza) e sem a barra lateral (`::before` oculto). Pedido do Gabriel: "tire as laterais e o fundo vermelho, deixe da mesma cor" (o visual veio do "padrão único" de cartões de 25/11, que ele não pediu).
Só visual, só nesta página; as outras telas seguem no padrão novo; gráficos, números e filtros não mudaram. Os 8 cartões ficam idênticos (conferido no navegador local).
Como desfazer: reverter o commit desta mudança (ou apagar o bloco `<style>` da página).
Pendente/risco: nova rodada de padronização dos cartões pode mexer de novo; o bloco é específico da página e deve resistir, mas conferir.


## 2026-11-26, Gabriel: Dashboard Devolução volta ao visual de cartão anterior (sem o vermelho do padrão novo) — v4.89.358
Onde: `index.html`, página Dashboard Devolução (de `id="devol-grid"` até o fim da página): os 6 cartões que tinham `class="fk-box" ... --c:var(--red)` (barra lateral, borda e fundo degradê avermelhados, vindos do "padrão único" de 25/11, v4.89.349 a 4.89.356) voltaram ao estilo anterior: `background:var(--bg-card2);border-radius:12px;padding:22px 24px;border-top:3px solid var(--red)` (o do último com `margin-top:20px`). Pedido do Gabriel: "tire isso, deixe normal" (ele não pediu a padronização; ela veio em commits da conta tropaupam-eng).
Só visual, só nesta tela; as outras telas seguem no padrão novo; nenhum dado, gráfico ou regra mudou.
Como desfazer: reverter o commit desta mudança.
Pendente/risco: se a padronização for reaplicada por cima (nova rodada de "cartões no padrão único"), esta tela pode voltar ao vermelho; avisar quem padroniza.


## 2026-11-23, Gabriel: Dashboard Devolução: tabela "Detalhe das ocorrências" ganha Quantidade e SKU · produtos devolvidos — v4.89.304
Onde: `index.html`, `_devolRenderDetalhe` (colunas novas na visão Geral; SKU também em "Era para ter ido" da visão Inversão) e helpers `_devolItensDe`, `_devolSkuDe`, `_devolProdLinhas`, `_devolQtdTotal`. `carregarDashDevolucao` busca `pedidos_itens_erp` (pedido, mercadoria, descricao) só dos pedidos das ocorrências com itens, em lotes de 60, com cache na sessão (voltou uma busca parecida com a que foi tirada na v4.89.298). SKU = `mercadoria` (código do ERP, sem o ".0"), ligado ao item pela descrição. Só leitura.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: item que não é achado no pedido do ERP (descrição diferente) aparece sem SKU; ocorrência sem itens detalhados usa o resumo gravado (sem SKU). O Excel de ocorrências ainda não tem SKU.

## 2026-11-23, Gabriel: Dashboard Devolução: gráfico "Erros por vendedor" vira "Vendedor" e mostra todos os vendedores, de qualquer motivo — v4.89.303
Onde: `index.html`, bloco "4) Vendedor" de `renderDashDevolucao` e o título/subtítulo do card. Antes só entravam 5 motivos fixos do Comercial (`DEVOL_MOTIVOS_VENDEDOR`), então filtrar "Produto incorreto", "Preço Incorreto" etc. deixava o gráfico vazio (33 de 94 ocorrências do Comercial ficavam de fora). Agora conta todas as ocorrências por vendedor do pedido, respeitando período, setor e motivo das roscas; clicar numa barra filtra o dashboard por qualquer ocorrência do vendedor. Só leitura.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: os números do gráfico mudam (agora somam todos os motivos). `DEVOL_MOTIVOS_VENDEDOR` e `_devolEhMotivoVendedor` ficaram sem uso. Vendedor sem cadastro no Cronos aparece como "Vendedor cód. N"; pedido inexistente no ERP aparece como "Sem vendedor".

## 2026-11-18, Gabriel: Dashboard Devolução: clicar num dia do gráfico de valor mostra os pedidos dele embaixo — v4.89.299
Onde: `index.html`. Clique num ponto do gráfico "Valor devolvido (R$) por dia" (ou semana) abre, dentro do mesmo card, a lista dos pedidos daquele ponto (pedido, rota, cliente, motivo, total/parcial, valor), respeitando período, setor, motivo e vendedor; o valor total da lista é o mesmo do ponto. Novos: `_devolPintarPedidosDia`, `devolSelecionarDia`, `_devolValorOcorr`, `_devolChaveGran` (o helper `_devolValorPorPeriodo` passou a usá-los); `carregarDashDevolucao` busca também `cliente`. Corrigido o plural da nota ("devoluções totais usam"). Só leitura.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: o clique redesenha o dashboard inteiro (padrão já usado nos outros gráficos). Trocar Dia/Semana ou o período fecha a lista.

## 2026-11-18, Gabriel: Dashboard Devolução: gráfico de linhas passa a mostrar o valor devolvido (R$) por dia/semana — v4.89.298
Onde: `index.html`, gráfico "Devoluções por tipo de unidade" virou "Valor devolvido (R$) por dia" (bloco no fim de `renderDashDevolucao` + helper `_devolValorPorPeriodo`). Soma o `valor_devolvido` de cada ocorrência; devolução TOTAL sem valor gravado usa o valor do pedido (`base_data.valor`, buscado só desses pedidos), contada à parte na nota; ocorrência sem valor nenhum fica de fora e a nota diz quantas. `carregarDashDevolucao` busca também `tipo_devolucao` e `valor_devolvido`, e deixou de buscar `pedidos_itens_erp` (as referências de unidade só serviam ao gráfico antigo). Só leitura. Mantidos Dia/Semana e o filtro por vendedor. O gráfico por tipo de unidade (quantidade) deixou de existir; para voltar, `git revert` deste commit.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: ocorrências antigas sem valor gravado (devolução parcial anterior a 08/10) não entram; só as TOTAIS são completadas pelo valor do pedido. As funções/constantes de tipo de unidade (`_devolTipoUnidade`, `DEVOL_UNID_TRECHO`) ficaram sem uso.

## 2026-11-18, Gabriel: Dashboard Devolução: detalhe por tipo de motivo (Geral e Inversão) + botão Exportar Excel nas Ocorrências da Distribuição — v4.89.297
Onde: `index.html`. (1) Card novo "Detalhe das ocorrências" no fim do Dashboard Devolução (`_devolRenderDetalhe`, chamado em `renderDashDevolucao`): visão Geral = data, pedido, rota, nº e nome do vendedor, motivo; visão Inversão (motivo com "inversão" no nome, escolhido ao clicar no gráfico de motivos) = produto que era para ter ido × produto que foi. Segue período, setor, motivo e vendedor. `carregarDashDevolucao` passou a buscar também rota, produto e produto_enviado_*, e o vendedor de TODOS os pedidos (antes só dos motivos de vendedor; o gráfico de vendedor continua filtrando pelos motivos). (2) Botão "Exportar Excel" na lista de Ocorrências (Distribuição) e função `exportarOcorrenciasXLSX`: todas as ocorrências (não só as 500 da tela), abas "Ocorrências" e "Produtos"; a coluna de produtos se chama "Produtos devolvidos" e as colunas "Inversão: produto que foi" só valem para inversão (nome ajustado a pedido do Gabriel, 2026-11-18). Só leitura, nenhuma tabela alterada. (3) Formulário de Ocorrências: o campo "produto que foi" (código e quantidade, obrigatório) passou a valer também para "Inversão na Entrega" (antes só "Inversão no Carregamento"), em `_ocorrEhInversaoCarregamento`; no Excel as colunas "Inversão: o que foi" ficam logo depois de "Produtos devolvidos". Pedido do Gabriel, 2026-11-18.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: "Inversão na Entrega" passa a exigir código e quantidade do produto que foi ao registrar (antes não pedia). "Foi" só existe nas inversões lançadas a partir de 12/11/2026 (as anteriores aparecem como "não registrado"). Outros motivos ainda não têm visão própria (usam a Geral).

## 2026-11-16, Gabriel: Dashboard Devolução: setor e motivo escolhidos nas roscas passam a filtrar também os gráficos por vendedor e por conferente; Motivos de devolução ficou clicável — v4.89.293
Onde: `index.html`, `renderDashDevolucao` (novos `_devolMotivoSel`, `devolSelecionarMotivo`, `devolSelecionarMotivoIdx`; `desenhar` e `legenda` generalizadas). Pedido do Gabriel: "porque o grafico de vendedores nao muda quando filtro em motivos por setor" e "em motivos de devolucao tambem quero filtrar".
Antes: clicar num setor só filtrava a rosca de motivos; Erros por vendedor sempre usava o período inteiro. Agora: (1) clicar num setor filtra Motivos, Erros por vendedor e Erros por conferente; (2) clicar numa fatia de Motivos de devolução (ou na legenda) filtra Motivos por setor, vendedor e conferente; clicar de novo solta; "Outros" não é clicável; trocar de setor solta o motivo; o botão Limpar solta os dois. Setor que não é Comercial deixa Erros por vendedor vazio (mensagem na tela) e só Armazém mostra conferente: é a consequência esperada, esses gráficos são de motivos de um setor só. O gráfico de devoluções por unidade segue só as datas do topo (como já era).
Só leitura, nenhum dado ou tabela mudou.
Como desfazer: reverter o commit desta mudança.
Pendente/risco: nenhum no banco.

## 2026-11-16, Gabriel: Painel de Indicadores: slide de Erro de conferência e Erro de motorista respeita as datas escolhidas — v4.89.292
Onde: `index.html`, `_pnHtmlDados` (chaves `erroConferencia` e `erroMotorista`). O card na tela já usava o intervalo de datas escolhido, mas ao gerar a apresentação (e a imagem do slide) o intervalo era ignorado e saía o mês acumulado. Agora o slide usa o mesmo período do card. No deck semanal o corte da semana continua tendo prioridade.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: os demais cards do Painel não têm seletor de data (usam o mês do filtro); só estes dois têm intervalo próprio.


## 2026-11-12, Gabriel: Ocorrências: "Produto incorreto" em primeiro lugar na lista de motivos — v4.89.288
Onde: `index.html`, `OCORR_MOTIVOS_PRIMEIROS` (lista nova, hoje `['produto incorreto']`) e `_ocorrOrdenarMotivos`, usadas em `_ocorrCarregarMotivosSelect`: depois de buscar os motivos, dentro de CADA setor os nomes da lista vão primeiro
(sem diferenciar acento/maiúscula) e o resto segue em ordem alfabética; o cache `_ocorrMotivosCache` já sai ordenado, então o formulário e o modal Editar mostram a mesma ordem. Os setores seguem na mesma ordem e nenhum motivo some.
No Comercial a lista fica: Produto incorreto, Cadastro do Cliente Incorreto, Forma de Pagamento Incorreto, Pedido Digitado com a Quantidade Incorreta, Pedido Duplicado - Comercial, Preço Incorreto. Para priorizar outro motivo, acrescentar o nome em
`OCORR_MOTIVOS_PRIMEIROS`. `APP_VERSION`/`version.json` 4.89.287 → 4.89.288. Interpretei "em primeiro lugar" como primeiro DENTRO do grupo Comercial (onde o motivo está), não no topo de toda a lista.
Observações de dado (não alterei nada): o Gabriel cadastrou "Produto incorreto" (setor Comercial, OTIF "falta", criado em 12/11); isso difere do que eu sugeri ("Erro do Vendedor"). Como o OTIF é "falta", ele NÃO é Erro do Vendedor e o gráfico
Erros por vendedor (que conta pelo nome "produto solicitado incorreto pelo vendedor") NÃO o conta.
Só leitura/apresentação; sem mudança de dado nem de estrutura. Como desfazer: `git revert` do commit desta entrada.

## 2026-11-12, Gabriel: Novo setor "Qualidade" nos motivos de devolução — v4.89.287
Onde: `index.html`. O setor era uma lista fixa em vários lugares; agora "qualidade" entra em: Cadastros › Motivos de Devolução (opção "🧪 Qualidade" no select de setor, `#mdv-setor-input`);
`MOTIVO_DEVOLUCAO_SETOR_LABEL` / `MOTIVO_DEVOLUCAO_SETOR_ICON` (grupo "Qualidade" no select de motivos de Ocorrências, só aparece se houver motivo no setor; ícone `award`); cor do selo do card
(`setorCor`, rosa #fce7f3/#9d174d); Dashboard Devolução (`DEVOL_SETORES`, slot de cor 6 = roxo, sem repetir os setores antigos); slide/Painel de devoluções por setor (`SETOR`, antes setor fora da lista virava "sem setor");
Nível de Serviço (`SETORES`, rótulo QUALIDADE #db2777 em vez de cair em OUTROS). `APP_VERSION`/`version.json` 4.89.286 → 4.89.287. Setores antigos e motivos existentes não mudam.
MOTIVO a cadastrar (pelo Gabriel, na tela Cadastros › Motivos de Devolução, não por mim): "Devolução por Qualidade Insuficiente", setor Qualidade, OTIF sugerido "Outro" (como os motivos de Mercado).
Risco: se a coluna `motivos_devolucao.setor` tiver uma restrição (CHECK) que só aceita os 5 setores antigos, o cadastro falha com erro na tela; aí é preciso um SQL do Daniel para liberar "qualidade" (não há SQL dessa tabela no repositório
para conferir; não dá para testar sem gravar). Não incluído: filtros/gráficos específicos de Qualidade e o Erro Conferente (continua só Armazém).
Só leitura/apresentação no código; sem mudança de dado nem de estrutura de banco. Como desfazer: `git revert` do commit desta entrada (e inativar o motivo no cadastro, se já criado).

## 2026-11-12, Gabriel: Motivo "Pedido Duplicado - Comercial" passa a se chamar "Pedido Duplicado" (código aceita os dois nomes) — v4.89.286
Onde: `index.html`, `DEVOL_MOTIVOS_VENDEDOR` ganha `'pedido duplicado'` (mantém `'pedido duplicado - comercial'`, para as ocorrências antigas e para o período até o cadastro ser renomeado) e os textos do
subtítulo do gráfico Erros por vendedor passam a dizer "Pedido Duplicado". `APP_VERSION`/`version.json` 4.89.285 → 4.89.286. Pedido do Gabriel ("esse motivo é só Pedido Duplicado e não Pedido Duplicado - Comercial").
DADO DE PRODUÇÃO A ALTERAR (quem roda é o Gabriel/Daniel no SQL Editor; eu NÃO alterei): tabela `motivos_devolucao`, id `f8ff0214-e894-48e8-9226-e2a4c0d470ad` (setor comercial, tipo_otif erro_pedido, criado em 03/10/2026):
VALOR ANTERIOR de `nome` = "Pedido Duplicado - Comercial" (novo: "Pedido Duplicado"); e `ocorrencias_distribuicao.motivo_nome` das 12 ocorrências com esse `motivo_id` (valor anterior igual: "Pedido Duplicado - Comercial", conferido por leitura em 12/11).
A tela Cadastros › Motivos de Devolução não tem como renomear (só ativar/inativar); por isso o SQL. Sem o UPDATE nas ocorrências, as antigas e as novas apareceriam com nomes diferentes nos gráficos por motivo.
SQL para voltar atrás: UPDATE ... SET nome = 'Pedido Duplicado - Comercial' (e motivo_nome igual) com o mesmo id/motivo_id.
Só leitura/apresentação no código; sem mudança de estrutura. Como desfazer o código: `git revert` do commit desta entrada.

## 2026-11-12, Gabriel: Dashboard Devolução › Erros por vendedor passa a contar "Produto solicitado incorreto pelo vendedor" — v4.89.285
Onde: `index.html`, `DEVOL_MOTIVOS_VENDEDOR` (lista de motivos do Comercial que são erro do vendedor, comparada pelo NOME, sem diferenciar maiúscula/espaços) ganha `'produto solicitado incorreto pelo vendedor'`, ao lado de
Forma de Pagamento Incorreto, Pedido Digitado com a Quantidade Incorreta e Pedido Duplicado - Comercial; textos do subtítulo do gráfico (HTML `#devol-sub-vend` e `subVend.textContent`) atualizados. `APP_VERSION`/`version.json` 4.89.284 → 4.89.285.
Contexto: o Gabriel vai cadastrar (pela tela Cadastros › Motivos de Devolução, não por mim) os motivos Mercado "Cliente não gostou da qualidade do produto" e "Cliente sem dinheiro no momento da entrega" (OTIF Outro) e
Comercial "Produto solicitado incorreto pelo vendedor" (OTIF Erro do Vendedor); "Pedido duplicado" já existe como "Pedido Duplicado - Comercial", não duplicar. ATENÇÃO: o motivo cadastrado precisa ter EXATAMENTE o nome
"Produto solicitado incorreto pelo vendedor" (maiúsculas não importam) para entrar no gráfico; nome diferente não conta. NÃO mexido: lista fixa de motivos de In Full do Nível de Serviço (`NS_MOTIVOS_INFULL`).
Só leitura/apresentação; sem mudança de dado nem de estrutura de banco. Como desfazer: `git revert` do commit desta entrada.

## 2026-11-12, Gabriel: Ocorrências › Inversão no Carregamento: campos "Código do produto" e "Quantidade que foi" — v4.89.284
Onde: `index.html`, Distribuição › Ocorrências › Registrar Ocorrência. Quando o motivo é "Inversão no Carregamento" (por nome, sem acento) aparece um bloco com "Código do produto *" (rótulo trocado a pedido do Gabriel; antes "Produto que foi (código)") e "Quantidade que foi *"
onde o operador digita o código e a quantidade do produto carregado no lugar; o produto que DEVIA ter ido continua sendo escolhido na lista da devolução. A descrição é buscada em
`pedidos_itens_erp.mercadoria` (código do ERP, ex.: "794.0" = SACOLA PTP REC VD 40X50 M; digitar "794" também acha) e mostrada em verde; código não achado grava só o código (aviso âmbar); caracteres fora de
letras/números/ponto/hífen são recusados. Código E quantidade (> 0, vírgula aceita) são obrigatórios SÓ nesse motivo. SUBITENS: existem 516 códigos com subitem e "913.0" e "913.1" são produtos DIFERENTES
(HAMBURGUEIRA ULTRA H03 100UN × BR 200UN); digitar "913" usa o ".0", mas AVISA em âmbar que também existe o ".1"; se só existir um "913.x" usa esse; se houver vários e nenhum ".0", NÃO escolhe e pede o código completo.
Funções novas: `_ocorrEhInversaoCarregamento`, `_ocorrMotivoMudou`, `_ocorrProdEnviadoDigitou`, `_ocorrBuscarProdEnviado`, `_ocorrLimparProdEnviado`, `_ocorrQtdProdEnviado`; alterados `salvarOcorrenciaLanc` e o card da
lista (`_renderOcorrenciasGeneric`: linha "Foi: <código> · <descrição> × <qtd>"). `APP_VERSION`/`version.json` 4.89.281 → 4.89.284.
BASE DE PRODUTOS: não existe cadastro de produtos no banco; a fonte é `pedidos_itens_erp` (itens dos pedidos do ERP desde 17/08/2026: 236.065 linhas, 5.525 códigos distintos, todos com descrição). Produto que nunca
apareceu em pedido desde agosto não é achado (grava só o código).
ESTRUTURA DE BANCO (quem cria é o Daniel ou quem tem acesso ao SQL Editor): arquivo `supabase/migrations/20261112_ocorrencias_produto_enviado.sql` adiciona 3 colunas opcionais em
`ocorrencias_distribuicao`: `produto_enviado_codigo`, `produto_enviado_descricao` e `produto_enviado_quantidade numeric(12,3)` (IF NOT EXISTS, sem RLS, não altera dado existente; quem já rodou a versão de 2 colunas roda de novo
e só cria a que falta). Conferido por leitura em 12/11: as colunas AINDA NÃO existiam.
Salvaguarda: outros motivos NÃO enviam as colunas novas (cadastro igual ao de sempre, independe da coluna); se a coluna não existir quando o motivo for Inversão, o formulário NÃO trava: registra e grava a
informação na observação ("Produto que foi: 794.0 - ... (qtd 3)"), avisando o operador. Não foi gravado nenhum dado de teste no banco.
Não feito (não pedido): mostrar o "produto que foi" no modal Editar da ocorrência e nos gráficos do Erro Conferente/Devolução.
Como desfazer: `git revert` do commit desta entrada; se as colunas forem criadas e precisarem sair: ALTER TABLE ... DROP COLUMN (só se vazias).
Pendente/risco: Daniel/o Gabriel rodar o SQL antes de publicar; avisar o Daniel (estrutura de banco).

## 2026-11-11, Gabriel: Erro Conferente: produtos, tipo do erro e por dia contam TODAS as ocorrências de Armazém — v4.89.277
Onde: `index.html`, `_errconfPassa(r, f, ign, todos)` (4º parâmetro novo) e `_errconfRender`. Os gráficos "Produtos com mais erros", "Tipo do erro" e "Erros por dia" (e a rosca de motivos) passam a incluir, por padrão,
também as ocorrências SEM conferência vinculada (antes só as atribuídas a conferente, com OK dele). Motivo: pedido do Gabriel ("a Frutas Cristalizada tem duas ocorrências e quando o gráfico fica normal não aparece";
"a ordem do maior para o menor é pela frequência de ocorrências"): uma das 2 era sem conferência e sumia no estado normal. A ordem dos produtos segue frequência de ocorrências (maior para menor), com quantidade devolvida
e nome só como desempate. Com os dados reais (01/10 a hoje, 36 ocorrências de Armazém): Filme Lusafilm 2, Frutas Cristalizada 2, Sacola Sopack 2, depois os de 1.
Filtros: escolher "sem conferência" (rosca ou barra cinza) mostra só as sem vínculo; escolher uma pessoa mostra só as dela; sem escolher nada mostra todas. NÃO mudam: os cartões do topo (Erros Atribuídos, Conferente com Mais Erros, Sem Conferência
Vinculada) e a lista de cartões por conferente (seguem só atribuídas por padrão). `APP_VERSION`/`version.json` 4.89.276 → 4.89.277. Só leitura/apresentação; sem mudança de dado nem de estrutura de banco.
Como desfazer: `git revert` do commit desta entrada.

## 2026-11-11, Gabriel: Erro Conferente: Data inicial e Data final — v4.89.276
Onde: `index.html`, página Armazém › Erro Conferente. Cabeçalho ganha "Data inicial" / "Data final" (`#errconf-ini`/`#errconf-fim`, classes `devol-data cm-data`: ícone claro + linha) e o botão
"Mês atual" (só aparece com período diferente do mês). Funções novas `_errconfPeriodo`, `errconfPeriodoMudou`, `errconfLimparPeriodo` (reaproveita `_devolMesAtual`); `carregarErroConferente` agora
busca só o período (`criado_em` do dia 1 00:00 ao último dia 23:59:59.999, fuso -03:00; antes buscava as 1.000 últimas de todo o histórico, sem datas; limite agora 5.000).
Regras (modelo do Dashboard Devolução): PADRÃO = MÊS ATUAL (antes mostrava todo o histórico: 8 atribuídas + 29 sem conferência = 37); campo vazio é preenchido, nunca busca "tudo"; só uma data
completa a outra pelo mês dela; inicial maior que final avisa e não consulta. O período vale pela DATA DA OCORRÊNCIA (`criado_em`), não pelo dia da conferência; a atribuição (OK em `conferencia_pedidos`,
mesma carga/pedido) não mudou. Mensagem sem dados: "...registrada neste período". `APP_VERSION`/`version.json` 4.89.275 → 4.89.276.
Valores com os dados reais de 11/11 (erros de Armazém / atribuídos / sem conferência): mês atual 13 / Jaqueline 2, Jacson 1 / 10; outubro 23 / Jaqueline 3, Pedro 1 / 19; 01/10 a 30/11 e ano 2026: 36 / Jaqueline 5,
Jacson 1, Pedro 1 / 29. ATENÇÃO: a ocorrência do pedido 67809 tem `criado_em` com ano 0026 (digitado errado na "Data da ocorrência") e por isso NÃO entra em nenhum período de 2026 (antes entrava na soma sem filtro: Jaqueline 6, total 37).
Só leitura; sem mudança de dado nem de estrutura de banco. Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: corrigir o `criado_em` do pedido 67809 (dado de produção, não alterado por mim).

## 2026-11-10, Gabriel: Erro Conferente: gráfico "Erros por conferente" ganha a barra cinza "Sem conferência vinculada" — v4.89.275
Onde: `index.html`, página Armazém › Erro Conferente, `_errconfRender` (gráfico por conferente) e subtítulo do cartão. O gráfico agora ignora também o filtro de cobertura
(`['conf','cob']`): mostra SEMPRE as pessoas (com OK dele no pedido) e, por último, uma barra cinza "Sem conferência vinculada" (ocorrências de Armazém sem registro de conferência
no pedido), então a soma das barras fecha com o total de erros de conferência (hoje 8 + 29 = 37). Clicar na barra cinza filtra os outros gráficos por "sem conferência" (clicar de novo limpa);
clicar numa pessoa filtra por ela, como antes. Com "sem conferência" ativo as pessoas ficam apagadas e a cinza destacada (antes o gráfico virava uma barra cinza só).
Subtítulo: "Ocorrências de Armazém por conferente (pedidos que ele deu como OK) · cinza = sem conferência vinculada · clique numa barra para filtrar".
NÃO mudam: os cartões do topo (Erros Atribuídos, Conferente com Mais Erros, Sem Conferência Vinculada), a regra de atribuição (OK em `conferencia_pedidos` na mesma carga/pedido) e os
outros gráficos (produtos, tipo do erro, por dia), que seguem só com as atribuídas até se escolher "sem conferência" na rosca ou na barra cinza. `APP_VERSION`/`version.json` 4.89.274 → 4.89.275.
Motivo: pedido do Gabriel ("o que for devolução por motivo do Armazém é o indicador Erro de conferência"; "por que o gráfico não mostra os sem conferente vinculado").
Só leitura/apresentação; sem mudança de dado nem de estrutura de banco. Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: o gráfico por conferente (37) e os de produto/tipo (8, por padrão) passam a ter totais diferentes até alguém escolher "sem conferência"; avaliar alinhar.

## 2026-11-10, Gabriel: Armazém › Aderência à conferência: pedido com ocorrência de motivo Armazém fica laranja — v4.89.274
Onde: `index.html`, `_aderDetalhe` (lista de pedidos de cada carga, ao clicar num dia do gráfico). Para os pedidos do dia busca em `ocorrencias_distribuicao`
(pedido, motivo_id, motivo_nome) e em `motivos_devolucao` (setor); se o motivo é do setor Armazém (por id, ou pelo nome quando a ocorrência não tem id; sem
diferenciar acento/maiúscula), o chip do pedido fica LARANJA (`#f97316`) em vez de verde/vermelho/cinza e mantém o ✔/✖/○ da conferência. A dica do chip mostra
"ocorrência de devolução (Armazém): <motivo>"; a legenda ganha "laranja = pedido com ocorrência de devolução de motivo Armazém". Outro setor não pinta. Se a consulta
das ocorrências falhar, os chips ficam como antes. Não muda a contagem "X de Y pedidos conferidos" nem os números do indicador. `APP_VERSION`/`version.json` 4.89.273 → 4.89.274.
Só leitura; sem mudança de dado nem de estrutura de banco.
Conferido em 10/11 nos dados reais: 12 ocorrências de Armazém desde 01/11 (motivos Falta no Carregamento, Inversão no Carregamento, Sobra de Produto); nenhuma cai nas cargas de
08/11 do print do Gabriel (por isso o 70429 ainda não fica laranja: não existe ocorrência dele). Dias para ver o laranja: 04/11 (carga 16017: pedidos 69004 e 68970) e 02/11 (carga 16185: pedido 69499).
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: nenhum conhecido; só aparece na rota externa (a tela só lista cargas de rota externa).

## 2026-11-09, Gabriel: Painel de Indicadores › Erro de conferência: Data inicial e Data final — v4.89.256
Onde: `index.html`. Acima do cartão (fora dele, então não vai na imagem baixada) entram "Data inicial" e "Data final" (`#pn-erroconf-ini`/`#pn-erroconf-fim`,
classes `devol-data cm-data`: ícone claro + linha) e o botão "Mês selecionado" (só aparece com período personalizado). Funções novas: `_pnPeriodoIntervalo`,
`_pnErroConfPeriodoAtual`, `_pnErroConfSincronizarUI`, `pnErroConfPeriodoMudou`, `pnErroConfLimparPeriodo`; alterados `_pnHtmlErroConferencia(mes, periodo)` e
`_pnCarregarCardDados` (caso `erroConferencia`). `APP_VERSION`/`version.json` 4.89.255 → 4.89.256.
Regras: padrão continua o mês do filtro do Painel (dia 1 até hoje); escolher datas busca só esse intervalo (dia inteiro, fuso -03:00) e muda o cabeçalho
("03/11 A 05/11/2026"; atravessando o ano mostra os dois anos). O período vale só para o mês do filtro em que foi escolhido: trocar o mês volta ao padrão. Só uma data
preenchida completa a outra (inicial → fim do mês dela; final → dia 1 do mês dela). Inicial maior que final avisa e não busca. O limite de 5.000 ocorrências agora é avisado
na nota do cartão. "Gerar Apresentação" (slide 7) NÃO muda: continua usando o mês inteiro.
Só leitura, sem mudança de dado nem de estrutura de banco.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: nenhum conhecido; teste visual do Gabriel em localhost (com login, o que eu não faço).

## 2026-11-09, Gabriel: Aderência — nome passa para "Aderência à conferência" — v4.89.246
Onde: `index.html`: rótulo do item no menu Armazém (`data-page="aderencia"`) e título da página (`<h2>` de `page-aderencia`). `APP_VERSION`/`version.json` 4.89.242 → 4.89.243.
Por quê: pedido do Gabriel: trocar "Aderência conferente" por "Aderência à conferência". Só texto: página, regras de acesso (admin e adm_armazem), funções e dados iguais. O título do topo da tela segue o
rótulo do menu. Entradas antigas deste registro mantêm o nome antigo (histórico). Empilhada na mudança da Aderência (4.89.242, ainda não publicada): vão juntas.
Testes: `node check.js` ok; conferido por leitura que os dois textos mudaram e que não sobrou o nome antigo no menu nem no título.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: baixo; teste visual do Gabriel.
## 2026-11-09, Gabriel: Aderência — só conta cargas que saíram, mostra rotas distintas e as previstas que não saíram — v4.89.246
Onde: `index.html`, Armazém › Aderência (conferente): `renderArmAderencia` (busca traz `ts_saiu` e separa as cargas que saíram das que não), `_aderPintar` (KPIs) e o
texto do filtro de datas. `APP_VERSION`/`version.json` 4.89.241 → 4.89.242.
Por quê: pedido do Gabriel: a quantidade de rotas da Aderência não batia com o real; conferir com o que é lançado em Distribuição › Expedição. Conferência (só leitura):
Aderência e Expedição usam a MESMA tabela (`demandas_rota`); sem duplicidade e sem carga faltando (outubro 63, novembro 27 com carga e não canceladas; a Expedição só mostra as
não concluídas, as concluídas vão para o Histórico). O que não batia: (1) o cartão "Cargas com saída no período" contava também cargas que ainda NÃO saíram (5 em novembro: em
formação, separação, carregamento ou pronto para viagem); (2) cargas ≠ rotas: 27 cargas de novembro eram 23 combinações de rota+dia (a mesma rota saiu em duas cargas no mesmo dia).
ORIGEM DA DATA: a previsão (`data_saida`) é lançada na Expedição ao criar a pré-carga; na saída, o modal "Registrar saída" grava `ts_saiu` (horário do clique) e SOBRESCREVE
`data_saida` com a data digitada no modal (desde 01/10). Das saídas desde 05/10, 37 ainda têm o dia do clique diferente de data_saida: todas pelo modal (Emerson/Administrador), em
geral data_saida 1 dia ANTES (registro no dia seguinte informando a data real da saída). Por isso NÃO foi usado ts_saiu como "dia real": contaria no dia do registro e não no da saída.
Antes de 01/10 data_saida era a data prevista (41 de 68 cargas de setembro diferiam do dia da saída).
O que mudou: (a) só entram nas contas as cargas que SAÍRAM (status saiu/fim_viagem/concluído, ou com `ts_saiu`) e o período filtra por `data_saida` (dia informado pela Expedição);
(b) novo cartão "Rotas (rota + dia)" ao lado de "Cargas que saíram no período"; (c) novo cartão "Previstas, ainda não saíram" com as cargas previstas para o período que não
saíram (primeiras 3 na legenda); some quando se escolhe um dia no gráfico; (d) percentuais e gráficos passam a considerar só as que saíram; (e) vínculo e conferência só são
buscados para as que saíram. Com os dados de 01 a 09/11: 22 saíram, 5 ainda não saíram (= 27 previstas), 19 rotas distintas. Só LÊ o banco; nada é gravado.
Testes: `node check.js` ok; 14 testes (saíram x pendentes, rotas distintas, percentuais, dia escolhido, listas vazias, buscas) + conferência com os dados reais.
Como desfazer: `git revert` do commit desta entrada (volta a contar também as que não saíram).
Pendente/risco: se algum dia a Expedição registrar a saída sem informar a data certa no modal, o dia fica errado (a tela confia nesse campo). Teste visual do Gabriel.
## 2026-11-07, Gabriel: Ocorrências (Distribuição) — rota aparece ao digitar o pedido, mesmo com base_data sem rota — v4.89.234
Onde: `index.html`, `_ocorrAutoFillCompleto` (campo "Rota" do formulário Registrar Ocorrência). `APP_VERSION`/`version.json` 4.89.233 → 4.89.234.
Causa: a rota vinha só de `base_data.rota` pelo pedido, e essa coluna está VAZIA em 40-60% dos pedidos (lido em 07/11: ago 777 de 3.131; set 1.527 de 3.382;
out 1.086 de 2.657; nov 319 de 532). Ex.: pedido 68204 (carga 16057) existe, trouxe cliente/carga, mas sem rota, e a tela dizia "(pedido não encontrado)".
O que muda: se o `base_data` não tem rota, usa a rota da CARGA: primeiro `lancamentos.rota`, depois `demandas_rota.rota` (Expedição). Mensagens: "(rota da carga #N,
preenchida automaticamente)"; "(pedido encontrado, mas sem rota no sistema — escolha a rota)" (antes dizia "pedido não encontrado" mesmo achando o pedido); "(pedido não
encontrado)" só quando o pedido não existe. Rota que não está no cadastro (RN, CASA NOVA, BOM JESUS...) agora é criada como opção no campo em vez de ficar em branco.
Se a pessoa digita outro pedido durante a busca, a resposta antiga não sobrescreve mais o campo.
Alcance medido (out/nov, amostra de 272 cargas com pedido sem rota): 80 resolvem por lancamentos/demandas_rota; 192 NÃO têm rota em tabela nenhuma (base_data,
lancamentos, demandas_rota, agendamentos_rotas); `pedidos_info_erp.rota_codigo_erp` é só um código numérico do ERP ("001" serve a rotas diferentes), não dá para virar nome.
Para esses 192, a pessoa escolhe a rota à mão (a mensagem agora diz isso).
Sem mudança de dado nem de estrutura de banco; só leitura.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco (Daniel/ERP): a CAUSA RAIZ é a importação/integração que grava `base_data` sem `rota` (e sem `und`/`rire`) em quase metade dos pedidos desde agosto.
Isso também afeta indicadores que usam `base_data.rota`. Vale investigar a origem (planilha ou Edge Function do ERP).

## 2026-11-06, Gabriel: Dashboard Devolução — período padrão = mês atual e carga só do período — v4.89.231
Onde: `index.html`, Análise › Dashboard Devolução: campos de data (agora `onchange="devolPeriodoMudou()"`), botão "Mês atual" (era "Limpar datas"), funções novas `_devolMesAtual`,
`_devolPeriodoNormalizado`, `devolPeriodoMudou` e ajustes em `carregarDashDevolucao`, `devolLimparDatas` e `renderDashDevolucao` (visibilidade do botão).
`APP_VERSION`/`version.json` 4.89.229 → 4.89.231 (nasceu como 4.89.230; a main já estava na 4.89.230 com outra mudança, então subiu mais uma).
Por quê: pedido do Gabriel: abrir já no mês atual, porque do jeito que estava podia ficar muito dado e pesar o banco. A tela buscava TODAS as ocorrências (até 5000) e TODOS os
itens da tabela (até 5000) a cada abertura, e isso só cresce. Agora: (1) data inicial e final já vêm com o mês atual (dia 1 ao último dia, fuso de Brasília; vira o mês só à
meia-noite de Brasília); (2) só o período escolhido é buscado no banco (`criado_em` >= início 00:00 e <= fim 23:59:59,999 em -03:00); (3) os itens vêm só das ocorrências do período,
em lotes de 80 (antes, a tabela inteira); (4) mudar uma data recarrega depois de 300 ms de pausa (uma busca, não uma por clique); (5) campo de data vazio é preenchido
(só a final: inicial = dia 1 do mês dela; só a inicial: final = último dia do mês dela), então nunca busca "tudo"; (6) o botão "Mês atual" volta ao padrão e só aparece quando o
período é outro; intervalo invertido continua avisando e não busca. Ocorrência com data impossível (ano 0026) fica fora, como já ficava quando havia filtro de data.
Medido com os dados de hoje (só leitura): novembro 26 ocorrências de 173 no total (143 em outubro), e a contagem do filtro no banco bate com a do filtro no navegador;
itens do lote de outubro 199 contra 382 da tabela inteira. O que sai da tela (setor, motivos, barras, vendedor, tipo de unidade) continua igual para o período escolhido.
Dados: só LÊ o banco; nada é gravado.
Testes: `node check.js` ok; 21 testes de lógica (mês atual e viradas de mês/fuso/bissexto, busca só do período, itens em lote, campo vazio, invertido, debounce, botão) +
conferência da consulta com os dados reais.
Como desfazer: `git revert` do commit desta entrada (volta a carregar tudo, sem período padrão).
Pendente/risco: quem quiser ver tudo escolhe um intervalo grande à mão (o limite de 5000 linhas continua). Teste visual do Gabriel.
## 2026-11-05, Gabriel: Erro Conferente — filtro cruzado nos gráficos (menos no de dia) — v4.89.222
Onde: `index.html`, página Armazém › Erro Conferente: JS reescrito (`_errconfRender`, `_errconfPassa`, `errconfFiltrar`, `errconfLimparFiltros`,
`_errconfDestruirGraficos`, `carregarErroConferente`) e marcação (faixa de filtros `errconf-filtros` e uma mensagem "sem dados" por gráfico).
`APP_VERSION`/`version.json` 4.89.221 → 4.89.222.
Por quê: pedido do Gabriel: "tirando o gráfico de linha, quero poder filtrar por qualquer um dos outros gráficos". Clicar numa barra (conferente, produto) ou numa
fatia/legenda (tipo do erro, quanto dá para atribuir) filtra os outros gráficos, o gráfico por dia e os cartões; clicar de novo no mesmo item tira o filtro; os
filtros somam (conferente + produto + tipo). Cada gráfico continua mostrando tudo da sua própria dimensão, com o item escolhido em destaque e o resto apagado.
Faixa "Filtros:" com um chip por filtro (✕ tira só ele) e "✕ Limpar filtros". Gráfico por dia (renomeado "Ocorrências por dia") não é clicável e segue os filtros.
"Quanto dá para atribuir": clicar em "Sem conferência vinculada" mostra no dashboard e nos cartões as ocorrências de Armazém SEM conferente (hoje 23: Falta 19 e
Inversão 4), com o cartão cinza "Sem conferência vinculada"; escolher um conferente sai desse modo e vice-versa. Para isso passou a buscar os produtos de TODAS as ocorrências
de Armazém (em lotes de 80), não só das atribuídas. KPIs do topo continuam do conjunto todo. Combinação sem ocorrência: cartões avisam com botão de limpar e cada gráfico
mostra "sem dados". Atualizar zera os filtros. O redesenho acontece fora do clique do gráfico (setTimeout), balões e cliques protegidos contra lista vazia (lições do
erro `dataIndex`/`handleEvent`). Só LÊ o banco; nada é gravado.
Testes: `node check.js` ok; 42 testes novos (cada gráfico com e sem filtro, filtros somados, destaque, "sem conferência", sair do modo, combinação vazia, destruir/recriar, falhas,
sem Chart.js, só Armazém) — substituem os de 4.89.220/221 (a estrutura mudou); conferido com mouse real na página de teste com dados reais (clique filtra, chips, barra apagada) e
sem erros de JavaScript.
Como desfazer: `git revert` do commit desta entrada (volta ao dashboard sem filtro, 4.89.221).
Pendente/risco: teste visual do Gabriel em localhost; poucos dados (5 atribuídas) deixam alguns filtros com pouco efeito.
## 2026-11-05, Gabriel: Erro Conferente — dashboard com 5 gráficos e produtos no erro — v4.89.221
Onde: `index.html`, página Armazém › Erro Conferente: bloco novo `errconf-dash` (entre os KPIs e os cartões), função nova `_errconfRenderDash` e
ajustes em `carregarErroConferente` (guarda cada erro atribuído, busca os itens e desenha). `APP_VERSION`/`version.json` 4.89.220 → 4.89.221. Empilhada na
mudança "só setor Armazém" (4.89.220, ainda não publicada): vão juntas.
Por quê: pedido do Gabriel: ver os produtos que foram com erro e criar dashboards com os dados do erro de conferente. Os produtos existem: todas as 28
ocorrências de Armazém têm itens detalhados em `ocorrencias_distribuicao_itens` (produto e quantidade). Usa só os erros ATRIBUÍDOS (mesma regra dos cartões:
motivo do setor Armazém em pedido que o conferente deu como OK). Cinco gráficos: (1) erros por conferente (barras, balão com o tipo); (2) produtos com
mais erros (top 8; barra = nº de ocorrências, balão = quantidade devolvida somada, porque as unidades dos produtos são diferentes); (3) tipo do erro (rosca
por motivo); (4) erros por dia (linha, dias sem erro entram com zero; data impossível, como ano 0026, fica de fora e uma nota avisa); (5) quanto dá para
atribuir (rosca: atribuídas x sem conferência vinculada). Os cartões por conferente também passam a mostrar o produto e a quantidade de cada ocorrência.
Cores da paleta validada do Dashboard Devolução (vermelho para erro); gráficos sem clique, balões protegidos contra lista vazia (lição do erro `dataIndex`).
Com os dados de hoje são 5 erros: Jaqueline 4 e Pedro Victor 1; produtos: sacolas, kit marmita, noz moscada. Só LÊ o banco; nada é gravado. Falha ao buscar os
produtos não derruba a tela (o gráfico de produtos avisa). Sem Chart.js, o bloco some e os cartões seguem.
Testes: `node check.js` ok; 18 testes novos (dados de cada gráfico, produtos, dia sem erro, data inválida, destruir/recriar, falhas, balões) + 12 da regra de
Armazém; página de teste com os dados reais e Chart.js verdadeiro conferida visualmente (rótulos dos eixos corrigidos para não cortar nomes).
Como desfazer: `git revert` do commit desta entrada (some o dashboard; a regra "só Armazém" fica).
Pendente/risco: poucos dados (5 erros) deixam alguns gráficos simples; teste visual do Gabriel em localhost.
## 2026-11-05, Gabriel: Erro Conferente — só ocorrências com motivo do setor Armazém — v4.89.220
Onde: `index.html`, página Armazém › Erro Conferente: `carregarErroConferente` (busca `motivos_devolucao` e filtra por setor `armazem`; a busca de
ocorrências passa a trazer `motivo_id,motivo_nome`), subtítulo da tela e mensagem de lista vazia. `APP_VERSION`/`version.json` 4.89.218 → 4.89.220 (a main andou).
Por quê: pedido do Gabriel ("só setor Armazém"). A tela contava como erro do conferente toda ocorrência de pedido que ele tinha dado OK, de qualquer setor de
motivo (só excluía os tipos erro_pedido e corte). Dos 23 erros que aparecia, só 5 eram de motivo Armazém (Falta no Carregamento); 12 eram Desistência do Cliente
(Mercado), 3 Produto Avariado (Logística), 2 de Distribuição e 1 sem motivo. Agora entram só os motivos do setor Armazém (Falta/Inversão no Carregamento e Sobra
de Produto), mantendo as exclusões de erro_pedido e corte e a regra "conferente deu OK". O setor vem de `motivos_devolucao` por id; ocorrência antiga só com o
nome do motivo casa pelo nome; ocorrência sem motivo não entra. O KPI "sem conferência vinculada" passa a contar só entre as ocorrências de Armazém. Com os dados
de hoje: 5 erros atribuídos, 23 sem conferência vinculada, mais erros Jaqueline Lopes da Silva (4).
Se a busca dos motivos falhar, a tela mostra o erro (não volta a contar tudo). Só LÊ o banco; nada é gravado.
Testes: `node check.js` ok; 12 testes (função real com dados falsos: só Armazém, antigo pelo nome, sem motivo fora, NOK/sem conferência/sem carga como "sem vínculo",
lista vazia, falha nos motivos) + conferência com os dados reais (5 erros, igual à análise feita antes da mudança).
Como desfazer: `git revert` do commit desta entrada (volta a contar todos os setores).
Pendente/risco: se depois quiserem incluir Produto Avariado (Logística), é só ampliar o filtro; teste visual do Gabriel.
## 2026-11-05, Gabriel: Menu — "Aderência conferente" passa de Distribuição para Armazém — v4.89.218
Onde: `index.html`, menu lateral: o item `data-page="aderencia"` saiu da seção Distribuição (ficava depois de Ocorrências) e foi para o fim da seção
Armazém, depois de "Erro Conferente". `APP_VERSION`/`version.json` 4.89.217 → 4.89.218.
Por quê: pedido do Gabriel. Só mudou o lugar do item no menu; página, regras de acesso (`data-perfil="admin,adm_armazem"`), funções e dados continuam
exatamente iguais. Conferido por leitura do HTML: o item aparece 1 vez só, e as duas seções ficaram com a ordem esperada.
Observação (não mexida): "aderencia" não está em `PAGINAS`/`PAGINAS_GRUPOS`, então perfis personalizados não conseguem receber essa página pela tela de
Perfis (só admin e adm_armazem a veem). Se quiser liberar a outros perfis, é uma mudança à parte.
Testes: `node check.js` ok. Nenhum dado tocado.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: baixo (só o lugar do item); teste visual do Gabriel.
## 2026-11-05, Gabriel: Crédito Manual — Editar e Excluir lançamentos no histórico (admin e perfil Devolução) — v4.89.217
Onde: `index.html`, página Distribuição › Histórico — Crédito Manual: `renderCreditoManual` (coluna "Ações" com ✏️ Editar e 🗑 Excluir) e funções novas
`cmEditar`, `cmFecharEditar`, `cmSalvarEdicao`, `cmExcluir` (logo depois de `renderCreditoManual`). `APP_VERSION`/`version.json` 4.89.208 → 4.89.217 (nasceu como 4.89.209 e foi mesclada com a main, que andou até 4.89.216).
Por quê: pedido do Gabriel: quem é admin ou tem o perfil "Devolução" (chave `devolu__o`, mesma regra do Editar das ocorrências, `_podeEditarOcorrencia`)
pode editar ou excluir lançamentos do histórico. Os outros perfis não veem a coluna nem os botões. A permissão é só da tela (tabelas sem RLS).
Editar: janela com pedido, código do cliente, valor do pedido, valor do crédito, emissão da nota (calendário claro), nota, peso faltante e evidência
(Sim/Não); mesmas validações do lançamento (pedido só números, crédito > 0, peso >= 0, evidência obrigatória). Só o que mudou vai ao banco
(`PATCH credito_manual_historico?id=eq.<id>`); campo apagado vira null. Excluir: pergunta antes (mostra pedido e valor, "não pode ser desfeita") e faz
`DELETE` só da linha escolhida (`credito_manual_historico?id=eq.<id>`).
Dados em produção: altera/apaga linhas da tabela nova `credito_manual_historico` SOMENTE por ação de um usuário permitido na tela. NÃO guarda o valor
anterior nem quem editou/excluiu (exigiria coluna/tabela nova de histórico: estrutura de banco, não feito). Excluir não tem volta.
Testes: `node check.js` ok; 29 testes de lógica (permissões por perfil, só-mudou-vai-ao-banco, validações, erro ao salvar, excluir confirmado/cancelado/
com erro) + 27 do preenchimento automático, todos passando. Sem teste com a tabela real e login (precisa de teste do Gabriel).
Como desfazer: `git revert` do commit desta entrada (some a coluna Ações; linhas já editadas/excluídas ficam como estão no banco).
Pendente/risco: decidir se vale guardar histórico de edição/exclusão (quem e quando; precisaria de coluna ou tabela nova); teste visual do Gabriel.
## 2026-11-04, Gabriel: nova página "Aderência conferente" no menu lateral, abaixo de Ocorrências (vínculo do conferente e check de conferência por dia) — v4.89.215 (PUBLICADO em 05/11/2026, commit c0acd1b)
Onde: `index.html`: item de menu `data-page="aderencia"` (visível para `admin` e `adm_armazem`) logo após "Ocorrências", página `page-aderencia`, gancho em `showPage`, funções novas `_aderCalcular` e `renderArmAderencia`. `version.json` e `APP_VERSION` 4.89.214 → 4.89.215. (Primeiro foi feita como aba dentro do Armazém; o Gabriel pediu uma seção abaixo de Ocorrências e a aba foi removida.)
Por quê: pedido do Gabriel: acompanhar diariamente se o conferente vincula a carga e faz o check de conferência no Cronos e identificar quem não está preenchendo. Escopo escolhido: só rotas externas (cargas de `demandas_rota`); as internas (Ceasa, Petrolina, Juazeiro) são conferidas no FDSAS. Só leitura: não grava nada e não cria tabela. Vínculo = linha em `atribuicoes_armazem` da demanda; check = pedidos distintos em `conferencia_pedidos` (ok/nok) contra `quantidade_pedidos`; dia = `data_saida`; cargas canceladas ficam de fora. Mostra KPIs do mês, tabela dia a dia (cargas sem conferente e quem vinculou) e tabela por conferente (do que menos preencheu ao que mais). Teste com outubro/2026: 63 cargas, 24 vinculadas, 14 com check completo, 39 saíram sem vínculo.
Como desfazer: `git revert` do commit desta entrada.
Atualização 2026-11-05 (mesma entrada): a página ganhou filtro de data inicial/final (com atalhos Este mês, Mês passado e 7 dias) ligado a tudo, gráfico de pedidos vinculados x conferidos por conferente, gráfico de pedidos conferidos por conferente (OK e Não OK) e gráfico de cargas do dia x conferidas. Só leitura, nada gravado. Pedidos vinculados = soma dos pedidos previstos das cargas vinculadas ao conferente (o vínculo é por carga); se outra pessoa conferiu no lugar, o primeiro aparece com sobra. Quando dois conferentes marcam o mesmo pedido, ele conta para os dois.
Atualização 2026-11-05 (2): clicar numa coluna do gráfico "Cargas do dia" abre embaixo as cargas do dia e cada pedido, conferido (OK), Não OK ou não conferido; os pedidos vêm de `base_data` e o check de `conferencia_pedidos`. Só leitura.
Atualização 2026-11-05 (3): o dia clicado no gráfico "Cargas do dia" passa a filtrar a página inteira (KPIs, os dois gráficos por conferente e as tabelas); clicar de novo ou em "Limpar filtro" volta ao período todo. Só leitura.
Atualização 2026-11-05 (4): removida a opção "Ocultar quem não registrou nada" (a tabela Por conferente mostra sempre todos).
Pendente/risco: conferentes que só atuam em rota interna (FDSAS) aparecem com zero; há a opção "Ocultar quem não registrou nada". Cargas de coleta não são separadas das demais.

## 2026-11-05, Gabriel: Crédito Manual — só código do cliente e valor do pedido são automáticos — v4.89.208
Onde: `index.html`, página Distribuição › Histórico — Crédito Manual (`page-credito-manual`): campo do pedido (busca ao digitar e ao sair do
campo), aviso embaixo do pedido, CSS `.cm-auto` e funções `cmAutoPreencher`, `cmPedidoMudou`, `_cmTravar`, `_cmDestravarAuto`, `cmLimparForm`.
`APP_VERSION`/`version.json` 4.89.207 → 4.89.208.
Por quê: pedido do Gabriel, ajustando a v4.89.202 (que tinha deixado tudo manual): pelo Nº do pedido o ERP (`pedidos_info_erp`: codigo_cliente, valor,
cliente, situacao; se faltar o valor, `base_data`) preenche SÓ o código do cliente e o valor do pedido. Emissão da nota, número da nota, valor do
crédito, peso faltante e evidência por foto continuam manuais (destacados). Campo preenchido pelo ERP fica travado e escuro (`.cm-auto`); se o ERP não
trouxe o dado (pedido não encontrado), o campo fica livre e destacado para digitar. Embaixo do pedido aparece o nome do cliente e, em pedido
cancelado (situação CA), um aviso vermelho que NÃO bloqueia. Trocar o pedido apaga na hora os dados travados do anterior; sair do campo sem mudar o
pedido não refaz a busca nem apaga o que foi digitado; "Limpar" destrava tudo. Salvar grava os valores como estão no campo (cópia do momento). Só LÊ
o banco (duas consultas por pedido); nada é gravado por esta mudança. Dado sobre emissão/nota deixou de ser consultado.
Testes: `node check.js` ok; 27 testes de lógica (preenche/trava, cancelado, fallback, não encontrado, trocar pedido, corrida de buscas, Limpar, erro e
nova tentativa, salvar, marcação da tela) passando. Sem teste com a tabela real se ela ainda não existir; teste visual do Gabriel pendente.
Como desfazer: `git revert` do commit desta entrada (volta ao 4.89.207, tudo manual).
Pendente/risco: tabela `credito_manual_historico` ainda precisa existir para salvar (ver entrada de 05/11 anterior); valor do pedido é o do ERP
(soma dos itens), que pode diferir do valor impresso na nota.
## 2026-11-05, Gabriel: Campos de data com ícone do calendário claro (Crédito Manual e Ocorrências) — v4.89.203
Onde: `index.html`: `#cm-emissao` (Histórico — Crédito Manual › Data de emissão da nota) passa de `.cm-semcal` (sem ícone) para `.cm-data` (ícone do
calendário claro + linha separadora); `#l-ocorr-data` (Distribuição › Ocorrências › Data da ocorrência) ganha a classe `.cm-data` (o ícone saía escuro,
quase invisível no tema escuro). Removido o CSS `.cm-semcal`, que não é mais usado (a emissão não vem mais do ERP). `APP_VERSION`/`version.json` 4.89.202 → 4.89.203.
Por quê: pedido do Gabriel: "crie o ícone de selecionar a data, como em Distribuição_Ocorrências" e "deixe o ícone BRANCO, como os outros".
Conferido em página de teste com o mesmo CSS, tema escuro e claro (ícone claro no escuro, escuro no claro). Não mexe em dado nem em estrutura de banco.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: nenhum conhecido; teste visual do Gabriel em localhost.

## 2026-11-04, Gabriel: Ocorrências (Distribuição) — mostra quem conferiu a carga e quem separou o pedido (FDSAS) — v4.89.193 (PUBLICADO em 04/11/2026, commit 136b11a)
Onde: `index.html`: variável `_ocorrFdsas` e função `_ocorrFdsasInfo` (novas), `carregarOcorrenciasDistrib` (lê uma
linha de `configuracoes`) e `_renderOcorrenciasGeneric` (chips "Conferiu (FDSAS)", "Separou (FDSAS)" e aviso de situação).
`version.json` e `APP_VERSION` 4.89.192 → 4.89.193.
Por quê: acompanhamento de devolução da expedição interna do CD, para chegar à causa raiz (treinamento etc.). O FDSAS
guarda quem conferiu cada carga e quem separou cada pedido; a tela já mostrava "sem conferente registrado" para a rota interna.
Como funciona: o Apps Script da planilha de integração (conta logisticadestak.emb) cruza as ocorrências de rota interna da
unidade `1 - CD` com as abas do FDSAS e grava o resultado, por id de ocorrência, em UMA linha da tabela `configuracoes`
(chave `fdsas_responsaveis`, mesmo padrão do MFV `mfv_v2`). A tela só LÊ essa linha. O campo `conferente` da ocorrência
NÃO é alterado. Sem a linha, ou para ocorrência fora do CD, a lista fica exatamente como antes.
Dado no Supabase: tabela `configuracoes`, chave `fdsas_responsaveis`, valor anterior: não existia (criada pelo script).
Sem tabela nem coluna novas, sem dinheiro. É a ponte provisória: a versão definitiva, com tabelas próprias no Cronos, será
pedida ao Daniel.
Como desfazer: `git revert` do commit desta entrada (a tela volta ao normal) e, se quiser, apagar a linha
(`delete from configuracoes where chave = 'fdsas_responsaveis'`) e desativar o gatilho `gerarRelatorio` no Apps Script.
Pendente/risco: o nome de quem separou/conferiu fica numa linha de configuracoes legível com a chave pública do Cronos (o
banco não tem controle de acesso, como a auditoria já aponta); levar ao Daniel. Teste visual do Gabriel em localhost antes de publicar.

## 2026-11-04, Gabriel: Ocorrências (Distribuição): valor TOTAL do produto na devolução parcial (troca do unitário) — v4.89.186
Onde: `index.html`: formulário Registrar Ocorrência: coluna "Valor do produto (R$) *" no lugar de "Valor unit." (nome pedido pelo Gabriel: "valor do produto", não "valor total"); `_ocorrValorTotalItem` (era `_ocorrPrecoItem`), `_ocorrQtdMudou` (nova), `_ocorrMarcarPrecoVazio`, `_ocorrRecalcValorDevolvido`, `salvarOcorrenciaLanc`.
Por quê: pedido do Gabriel ("aqui não é valor unitário, substitua para valor total do produto"). O valor digitado é o total do produto na devolução, SEM multiplicar pela quantidade; "Valor a devolver" = soma dos totais. Quando o ERP tem o preço, o total vem preenchido (preço × qtd) e acompanha a quantidade até a pessoa digitar. Obrigatório (> 0) em todo produto marcado. Gravação: `ocorrencias_distribuicao_itens.valor_total` = total digitado; `valor_unitario` = total ÷ quantidade (a edição de ocorrência recalcula em cima dele); `ocorrencias_distribuicao.valor_devolvido` = soma. Colunas que já existiam; sem mudança de estrutura. Registros feitos com a v4.89.183 (unitário × qtd) não mudam.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: se a intenção era o total da LINHA DA NOTA (proporcional à quantidade devolvida), o cálculo muda; confirmar com o Gabriel no teste.

## 2026-11-04, Gabriel: Ocorrências (Distribuição) — valor unitário obrigatório na devolução parcial — v4.89.183
Onde: `index.html`: formulário "Registrar Ocorrência": `_ocorrAtualizarItensUI` (coluna nova "Valor unit. (R$) *"
em cada produto), `_ocorrToggleItemQtd`, `_ocorrRecalcValorDevolvido`, `salvarOcorrenciaLanc`; helpers novos
`_ocorrPrecoItem` e `_ocorrMarcarPrecoVazio`. `version.json` e `APP_VERSION` 4.89.182 → 4.89.183 (trabalho feito em 22/10 e parado; atualizado com a main em 04/11, conflito só na versão).
Por quê: pedido do Gabriel. Desde 18/09 quase todo item do ERP chega sem preço unitário (100% em outubro), e a
ocorrência acabava mostrando "(valor do pedido)", que superestima a devolução parcial. Agora, na devolução
PARCIAL, cada produto marcado tem um campo de valor unitário OBRIGATÓRIO: vem pré-preenchido quando o ERP tem o
preço e vazio quando não tem. Sem valor (ou valor 0) o sistema não registra, destaca o campo em vermelho e avisa
qual produto falta. O "Valor a devolver" do formulário atualiza ao digitar. O valor digitado é gravado em
`ocorrencias_distribuicao_itens.valor_unitario` e o total em `ocorrencias_distribuicao.valor_devolvido`
(colunas que já existiam; nenhuma coluna nova). Valores gravados em centavos (arredondados).
Devolução TOTAL não mudou. As 41 ocorrências parciais antigas sem valor NÃO mudam sozinhas.
Sem mudança de estrutura de banco. Causa raiz (preço não chega do ERP) segue pendente com o Daniel.
Rótulo no histórico (pedido do Gabriel, 04/11): parcial registrada a partir de 04/11/2026 com valor devolvido mostra
"R$ X (valor da nota)" em vez de "R$ X devolvido" (`_renderOcorrenciasGeneric`, variável `valorDaNota`, corte por `criado_em`).
As anteriores seguem como estavam ("devolvido" ou "(valor do pedido)").
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: teste visual do Gabriel em localhost antes de publicar. O valor depende de digitação.

## 2026-11-05, Gabriel: Histórico — Crédito Manual: todos os campos manuais + SQL da tabela — v4.89.202
Onde: `index.html`, página Distribuição › Histórico — Crédito Manual (`page-credito-manual`). Tirado o preenchimento automático: o pedido não consulta mais
`pedidos_info_erp`/`base_data`; código do cliente, valor do pedido, emissão e nota ficam em branco, editáveis e destacados como os outros.
Removidos `cmAutoPreencher`, `cmPedidoMudou`, `_cmTravar`, `_cmDestravarAuto` e o CSS `.cm-auto`; texto da tela agora diz que é tudo manual.
Obrigatórios continuam: pedido, valor do crédito e evidência por foto (Sim/Não); os demais são opcionais como antes.
`APP_VERSION`/`version.json` 4.89.201 → 4.89.202 (a main andou para 4.89.201 com outra mudança; sem conflito de texto, só o número).
TABELA (ESTRUTURA DE BANCO, quem cria é o Daniel): arquivo novo `supabase/migrations/20261105_credito_manual_historico.sql` (IF NOT EXISTS, sem RLS, não
mexe em dado nenhum) com as colunas que o código já usa. Confirmado em 05/11 por leitura que a tabela NÃO existe (PGRST205). Enquanto não for criada, a lista
mostra o aviso e salvar também falha. NÃO foi criada por mim (só tenho a chave anon, que não faz DDL).
Como desfazer: `git revert` do commit desta entrada (volta o preenchimento automático). Se a tabela for criada e precisar sair: drop table public.credito_manual_historico (só se estiver vazia).
Pendente/risco: Daniel criar a tabela (dinheiro + estrutura: avisar antes de publicar); teste visual do Gabriel em localhost.

## 2026-10-30, Gabriel: Carregamento no Prazo (Visão Anual): clique nas barras de EVOLUÇÃO MENSAL filtra o mês — v4.89.126
Onde: `index.html`: `_toggleMesCarregAno` (nova), `carregarPainelCarregamentoPrazoAno` (passa `onMesClick`/`mesSelIdx`/`pctView` ao
`_renderCardVisaoAnualPercentual`, que já existia) e `_calcNoPrazoAno` (devolve também `porMes` {noPrazo, fora}). Mesma regra do
Absenteísmo: clique = só esse mês, clique de novo desmarca, Ctrl+clique soma, Shift+clique intervalo, "✕ Limpar filtros" volta ao ano. Com
mês(es) marcado(s): "RESULTADO DE <MÊS>" e NO PRAZO/FORA DO PRAZO/registros passam a ser só dos meses marcados (vários meses = soma no
prazo ÷ soma total). O número grande segue sendo o acumulado do ano. Clique só troca a seleção, sem recalcular os 12 meses (cache
`window._carregAnoCache`, vale para o mesmo ano/unidade/filtro R.I./R.E.). A seleção usa o mesmo armazenamento do Absenteísmo
(`_absAnoMesSelPorPrefixo['carreg-prazo']`), então zera ao trocar mês/unidade no topo. Não toca em dados do Supabase.
Como desfazer: `git revert` deste commit (volta ao 4.89.125, só sem o clique).
Pendente/risco: baixo; só visual/cliente.

## 2026-10-30, Gabriel: Carregamento no Prazo alimentado pela planilha de Rotas Externas (regra final) — v4.89.125
Onde: `index.html`, Painel de Indicadores › aba Carregamento no Prazo. Funções novas (antes de `abrirModalLancarMotivosPrazo`):
`_parseRotasExternasXlsx`, `_calcCarregPlanilha`, `_dataPlanilha`, `_chaveSemanasCarreg`, `importarPlanilhaMotivosPrazo`,
`_impCarregarAtuais`, `_impMostrarPrevia`, `_impTrocarUnidade`, `_impGravar`, `_impFechar`, `_carregPrazoDaPlanilha`,
`_renderCarregPrazoPlanilha`. Alterados: cabeçalho do cartão "Análise por Motivo" (botão "Importar planilha"; "Baixar Imagem"
deslocado), `carregarPainelCarregamentoPrazo` (mensal), `_calcCarregamentoNoPrazoMes` e `_calcNoPrazoAno` (visão anual) e descrições da
composição anual. `APP_VERSION`/`version.json`: 4.89.117 → 4.89.125 (as 4.89.118 a 4.89.124 nunca foram publicadas; esta entrada as
substitui).
Ajuste (30/10, após teste do Gabriel): na Visão Anual, mês DEPOIS do último mês importado da planilha (ex.: OUT sem planilha) fica em
branco: não mostra 100%, não entra no acumulado do ano nem nos totais (`carregarPainelCarregamentoPrazoAno`, wrapper `calcMesAno`).
Meses antes do último importado seguem pelo sistema. Para desfazer: remover o wrapper e voltar a passar `_calcCarregamentoNoPrazoMes`.
Por quê: pedido do Gabriel: "alimente o Carregamento no Prazo com a planilha Rotas externas -2026". Três versões minhas saíram erradas
(denominador de motivos; tabela SEM 1..5 digitada à mão; Rota Extra fora do OK). REGRA FINAL (Gabriel, 30/10): cada linha da planilha é um
carregamento. Só contam as colunas Data, Dia da Semana, Nome da Rota e "Status de carregamento" (antes chamada "Rota no prazo": os dois
nomes funcionam). Total = linhas com status. OK = "Carregamento ok" E "Rota Extra" (toda rota extra foi carregamento OK). NOK = "Valor
abaixo da meta", "Falta de Veículo", "Atraso no carregamento", "Atraso do motorista" (e qualquer status desconhecido). % = OK ÷ total,
por semana e no mês. Valor expedido, meta, % atingido e a coluna "Status" de meta NÃO são usados. Semana = a do mês pela data (domingo a
sábado; a 1ª vai até o primeiro sábado). Linha sem status não conta. Linha com data de outro mês (provável erro de digitação: 15/9 e
16/9 na aba de outubro; 4/8, 17/8, 26/8 e 31/8 na de setembro) conta no mês da aba, na semana da linha anterior, e a prévia avisa.
Resultado com a planilha atual: Setembro 69 de 85 = 81,2%; Outubro 51 de 63 = 81,0%.
O que faz: 1) "Importar planilha" lê as abas de mês, mostra PRÉVIA (por semana e mês, motivos hoje × planilha, avisos) e só grava ao
clicar em Gravar (unidade: a do filtro do Painel ou "1 - CD"; mês igual ao do sistema vem desmarcado; motivo novo é cadastrado).
2) Grava motivos em `liberacao_prazo_motivos_mes` (upsert, mesma tabela do "Lançar Motivos") e as semanas {sem,total,noPrazo} em
`configuracoes` (JSON, chave `carregamento_prazo_semanas_<ano>_<mes>_<unidade>`; PATCH se existir, senão POST). Sem tabela/coluna nova,
sem DELETE; NÃO guarda o valor anterior (a prévia mostra "hoje no sistema"). Nada gravado por mim.
3) Mês com semanas importadas: cartão mensal "Carregamento no Prazo · Rotas Externas" (acumulado do mês, meta 90%, % por semana com "x de
y", quantidade de carregamentos por semana, no prazo/fora/total) e a Visão Anual usa o % do mês. Mês sem importação, ou com filtro
R.I./R.E. (a planilha não tem), segue o cálculo do sistema como antes (decisão assumida: manter o sistema nos meses sem planilha; hoje
isso mistura dois métodos no acumulado do ano: Jan a Ago 100% pelo sistema contra ~81% da planilha). Sem unidade ("Todas"): soma as
unidades com planilha no mês.
Filtro R.I./R.E. (corrigido na 4.89.122): a planilha é de ROTAS EXTERNAS. Com o filtro R.I. (rota interna) o indicador segue o cálculo do
sistema; com R.E. e com "Todas" os meses importados usam a planilha (antes eu ignorava a planilha em qualquer um dos dois filtros). Achado
no print do Gabriel: filtro R.I. ligado e nada ainda importado no banco, então Set/Out apareciam 100% pelo sistema. Em "Todas" a planilha
(só externas) substitui o número do mês inteiro: confirmar com o Gabriel se prefere só em R.E.Erro ao gravar (4.89.125): no 1º teste real do Gabriel o Gravar falhou com `duplicate key value violates unique constraint
"liberacao_prazo_motivos_mes_mes_ano_unidade_motivo_nome"` (código 23505, chave (2026-09, 1 - CD, Atraso no carregamento)). Causa: o upsert
(`Prefer: resolution=merge-duplicates`) não dizia ao PostgREST em quais colunas está o conflito; sem `?on_conflict=`, ele só considera a chave
primária e tentava INSERIR de novo o mês que já existia (Setembro, lançado em 29/10). Correção: `liberacao_prazo_motivos_mes?on_conflict=mes_ano,unidade,motivo_nome`
na importação (`_impGravar`) e, pelo mesmo motivo, em "Lançar Motivos" (`mlpSalvarTudo`: salvar de novo um mês existente dava o mesmo erro).
Nada foi gravado na tentativa que falhou (o erro veio no 1º passo, antes das semanas). 7 testes novos do fluxo de gravação (upsert com
on_conflict, motivo novo, POST/PATCH da configuração, erro sem efeito colateral). Não consegui testar contra o banco real sem gravar dado;
se o Gravar ainda errar, mandar o print da mensagem.Planilha nova (4.89.124): o Gabriel passou a usar só as colunas Data, Dia Semana, Nome da Rota e "Status de carregamento" (o arquivo
"Rotas externas -2026 (1).xlsx" de 30/10 tem só a aba de Setembro; a de Outubro saiu dele). Conferido com o arquivo real: a aba é lida sem
ajuste (cabeçalho em E3, bloco "Análise por motivo" em Q:V), Setembro = 85 carregamentos, 69 OK = 81,2%; os 4 status são escritos sempre
igual (sem espaço sobrando). "Dia Semana" é fórmula da data, então não serve para achar data errada. Ajustes: (1) data digitada em mês
VIZINHO (4/8, 17/8, 26/8 numa aba de setembro; 15/9 e 16/9 numa de outubro) passa a valer como o MESMO DIA do mês da aba só para definir a
semana (antes herdava a semana da linha anterior, errando por ex. 26/8 → semana 5 em vez de 4); o total do mês não muda e a prévia avisa
"vale corrigir na planilha"; dia inexistente (31/8 → 31/9) e datas muito fora herdam a semana anterior; (2) aba sem o nome do mês no título
passa a usar o mês (e ano) mais frequente das datas, com aviso. Linha em vermelho (L14, Rota Extra 4/8) não é lida (a cor não conta).Aviso com botão nos cartões (4.89.123): depois de dois prints "ainda errado" do Gabriel (Set/Out em 100% pelo sistema), a conferência no
banco mostrou que NADA tinha sido importado (nenhuma chave `carregamento_prazo_semanas_*`, nenhum motivo de Outubro): a tela estava certa
para o que havia no banco, mas não dizia isso. Agora, no topo dos cartões mensal e anual de Carregamento no Prazo (FORA do cartão, não vai
na imagem baixada), há um aviso com o botão "Importar planilha": "Nenhuma planilha de Rotas Externas importada em 2026", "Meses pela
planilha: SET, OUT. Os demais vêm do sistema", "Este mês está pela planilha" / "ainda não tem planilha importada" e, com filtro R.I., "a
planilha só vale em R.E. ou Todas". Auxiliares: `_barraPlanilhaCarreg`, `_mesesComPlanilhaCarreg`. O botão antigo (em "Análise por Motivo",
mais embaixo) continua. 9 testes novos.Observação sobre a planilha (auditoria, 30/10): o bloco "Análise por motivo" é fórmula e continua igual (conta a coluna de status); a
tabela SEM 1..5 é digitada à mão e não é usada.
Testes: `node check.js` ok; 27 testes do leitor/cálculo (cálculo independente por data e por linha sobre os dados reais; layout novo de 4
colunas; nome antigo e novo do cabeçalho; status desconhecido = NOK), 5 de integração mensal/anual, planilha real lida com a biblioteca XLSX
no navegador (prévia) e regressão igual à da main.
Como desfazer: `git revert` do commit desta entrada (dados importados continuam no banco; remover as chaves `carregamento_prazo_semanas_*`
em `configuracoes` volta o indicador ao cálculo do sistema).
Pendente/risco: teste visual do Gabriel em localhost (botão, prévia, Gravar, cartão mensal e visão anual).
## 2026-10-29, Gabriel: Painel de Indicadores — padrão "acumulado do ano + resultado do mês" só nas VISÕES ANUAIS; mensais voltam ao acumulado do mês — v4.89.115
Onde: `index.html`: `renderCustoArmazem` e `renderReceitaArmazem` (mensais), `_renderCardVisaoAnualPercentual` (cartão anual em %:
Absenteísmo Armazém/Expedição/Recebimento/Distribuição, OTIF, prazos, disponibilidade...) e `renderRelatorioAbsenteismo` (mensal).
`APP_VERSION` e `version.json`: 4.89.115 (main estava em 4.89.114; mesclada, conflito só de versão).
Por quê: correção de um erro meu. O pedido do Gabriel tinha sido feito olhando as VISÕES ANUAIS e eu apliquei também nas mensais.
Ele corrigiu: "na visão mensal está acumulado do ano mas é acumulado do mês" e "a visão anual do Absenteísmo ainda está errada".
Agora:
- Visão ANUAL (Custo, Receita, Absenteísmo e os demais cartões em %): número grande = ACUMULADO NO ANO; ao lado "RESULTADO DE
  <MÊS>/<ANO>" (mês clicado nas barras ou, sem clique, o mês do filtro do Painel; "—" se o mês não tem dado) e a META DEFINIDA.
  No cartão em %, o "RESULTADO" que ficava embaixo da composição saiu (virou o bloco ao lado do número grande, com a etiqueta
  DENTRO/FORA DA META do mês). Composição 1, 2, 3 em ordem decrescente (já da v4.89.114).
- Visão MENSAL: número grande = ACUMULADO NO MÊS (ou da semana clicada), como era. Custo e Receita mensais: o antigo "MAIOR
  CATEGORIA" saiu e no lugar fica "ACUMULADO NO ANO" (suposição minha; confirmar com o Gabriel). Absenteísmo mensal: voltou ao
  original (acumulado do mês + meta) e o cálculo do ano em segundo plano que eu tinha incluído SAIU (sem custo extra).
Substitui os itens 2 (mensais) da entrada da v4.89.114 logo abaixo e a entrada de Absenteísmo mensal da v4.89.115 anterior
(nunca publicadas).
Dados: nada gravado; só leitura. Nenhuma coluna nova.
Testes: `node check.js` ok; 20 testes de Custo/Receita (anual e mensal), 11 do cartão em % (resultado do mês, mês clicado, sem
dado, sem meta, invertido) e regressão igual à da main (falhas antigas de ambiente: `_ic` não existe no teste).
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: teste visual do Gabriel nas visões anual e mensal de Absenteísmo, Custo e Receita.
## 2026-10-29, Gabriel: Painel de Indicadores — composição 1, 2, 3 em ordem decrescente e cartões de Custo/Receita com acumulado do ano + resultado do mês — v4.89.114
Onde: `index.html`, Painel de Indicadores: `renderCustoArmazem`, `renderCustoArmazemAno`, `renderReceitaArmazem`,
`renderReceitaArmazemAno` (cartões de Custo e Receitas Armazém, mensal e anual); `_renderCardVisaoAnualPercentual`
(cartão em % de OTIF, prazos, disponibilidade, absenteísmo anual etc.) e a lista de composição do Absenteísmo mensal.
`APP_VERSION` e `version.json`: 4.89.113 → 4.89.114 (já em cima da main com a v4.89.113).
Por quê: pedido do Gabriel, "em todos os dashboards do Painel de Indicadores":
1) Composição em ordem decrescente de valor e numerada "1, 2, 3" (antes "01, 02, 03"). Custo/Receita já vinham
   ordenados por valor; nos cartões em % (e Absenteísmo mensal) agora também ordena do maior para o menor (empate
   mantém a ordem original). Atenção: em Disponibilidade os itens ALTA/MÉDIA/BAIXA passam a seguir a quantidade.
2) Custo e Receitas Armazém (mensal e anual): o número grande é SEMPRE o "ACUMULADO NO ANO" (mesma unidade filtrada),
   não muda ao escolher mês ou semana. O bloco "MAIOR CATEGORIA" (nome + valor) saiu e no lugar entra "RESULTADO DE
   <MÊS>/<ANO>" com o total do mês: o mês clicado nas barras (anual) ou, sem clique, o mês do filtro do Painel. Na
   visão mensal é o mês inteiro (a semana clicada continua filtrando só a composição). Em Receita mensal o
   "ACUMULADO NO ANO" pequeno foi removido (virou o número grande). O link "ver ano inteiro/mês inteiro" continua.
Os cartões em % já tinham o acumulado do ano fixo e o bloco "RESULTADO" do mês: só receberam a numeração e a ordem.
Dados: nada gravado; só leitura. Nenhuma coluna nova.
Testes: `node check.js` ok; 19 testes de lógica novos (ano, mês, unidade, mês clicado, semana clicada, mês sem dados,
ordem e numeração nos 4 cartões) + cartão em %; conferido visualmente com dados fictícios. Regressão igual à da main
(falhas antigas de ambiente: `_ic` não existe no teste).
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: teste visual do Gabriel em localhost (Custo e Receita, mensal e anual, com e sem mês/semana clicados).
## 2026-10-29, Gabriel: crédito manual — data de emissão da nota sem calendário e sem a linha — v4.89.104
Onde: `index.html`, aba "Histórico - crédito manual": CSS `.cm-semcal` e a classe do campo `cm-emissao` (era `cm-data`).
`APP_VERSION` e `version.json`: 4.89.103 → 4.89.104.
Por quê: pedido do Gabriel: como a data de emissão vem do ERP, tirar o ícone do calendário e a linha branca antes dele. O
campo continua sendo do tipo data: quando o ERP não traz a emissão (pedido sem nota) dá para digitar a data à mão
(dd/mm/aaaa), só não há mais o seletor de calendário. O campo de data da janela "Editar ocorrência" continua com calendário
e linha (classe `cm-data`, inalterada). A regra de calendário claro + linha vale para campos de data que a pessoa preenche;
este é a exceção por ser automático.
Testes: `node check.js` ok; 63 testes de lógica passando; conferido visualmente numa página de teste. Nenhum dado tocado.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: teste visual do Gabriel.
## 2026-10-29, Gabriel: crédito manual — campos de preenchimento MANUAL mais claros e destacados — v4.89.103
Onde: `index.html`, aba "Histórico - crédito manual": CSS `.cm-manual` (variáveis `--cm-realce` / `--cm-fundo`), marcação dos
campos pedido, valor do crédito e peso faltante, contorno dos botões Sim/Não, `_cmTravar` e `_cmDestravarAuto`.
`APP_VERSION` e `version.json`: 4.89.102 → 4.89.103.
Por quê: pedido do Gabriel, invertendo a decisão da v4.89.102: os campos que se preenchem à mão ficam mais claros (contorno
e fundo claros no tema escuro; contorno azul com fundo branco no tema claro) e os automáticos continuam como estavam
(escuros e travados). Destacados: Nº do pedido, valor do crédito, peso faltante e os botões Sim/Não. Um campo que o ERP
costuma preencher mas não trouxe (pedido sem nota, não encontrado) também fica destacado, para mostrar que é preciso
digitar. Nada mudou na lógica de gravar nem nos dados.
Testes: `node check.js` ok; 60 testes de lógica passando; conferido visualmente numa página de teste.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: teste visual do Gabriel; a main andou (v4.89.102 de outra mudança), então a publicação pede mesclar e
subir a versão.
## 2026-10-29, Gabriel: crédito manual — campos do ERP travados, com contorno escuro, e sem o texto azul — v4.89.102
Onde: `index.html`, aba "Histórico - crédito manual": CSS `.cm-auto`, estado `_cmPedidoBuscado`, ajudantes `_cmTravar` /
`_cmDestravarAuto`, `cmAutoPreencher` e `cmLimparForm`. `APP_VERSION` e `version.json`: 4.89.101 → 4.89.102.
Por quê: pedido do Gabriel: (1) tirar o texto azul "(preenchido automaticamente)"; (2) campos preenchidos pelo ERP com o
contorno mais escuro; (3) esses campos travados. Os 4 campos (código do cliente, valor do pedido, data de emissão, número da
nota) ficam somente leitura e escuros SÓ quando o ERP trouxe o dado; se não trouxe (pedido sem nota, não encontrado), o campo
fica livre para digitar. Ao trocar o pedido, os dados travados do anterior somem na hora (não fica dado de outro pedido
travado); sair do campo do pedido sem mudá-lo não refaz a busca nem apaga o que foi digitado; "Limpar" destrava tudo. Em
tema claro o contorno é cinza-escuro. Mudança de decisão: antes os campos automáticos eram editáveis ("você pode corrigir");
agora só se corrige o que o ERP não trouxe. Se um dado do ERP estiver errado, hoje não dá para corrigir na tela.
Testes: `node check.js` ok; 54 testes de lógica (travamento, troca de pedido, blur, Limpar, erro e nova tentativa) passando;
conferido visualmente o contorno escuro numa página de teste. Nenhum dado do banco foi tocado.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: teste visual do Gabriel; decidir se algum campo travado deve poder ser destravado por admin.
## 2026-10-29, Gabriel: nova aba "Histórico - crédito manual" em Distribuição — v4.89.101 (PUBLICADA; tabela ainda pendente)
Onde: `index.html`: item novo no menu Distribuição (`data-page="credito-manual"`, só `admin` por padrão), página
`page-credito-manual` (antes de `page-geral`), rota em `showPage`, entradas em `PAGINAS` e `PAGINAS_GRUPOS` (para liberar
a outros perfis pela tela de Perfis) e o bloco de funções `cm*` / `carregarCreditoManual` / `renderCreditoManual` (antes de
`renderFrotaStatus`). `APP_VERSION` e `version.json`: 4.89.95 → 4.89.101 (97 = aviso de pedido cancelado; 98 = evidência por foto; 99 = ícone do calendário claro; 100 = linha clara antes do ícone; 101 = só a mescla com a main).
Por quê: pedido do Gabriel: aba para lançar crédito manual por pedido. Digitados: pedido, valor do crédito manual e peso
faltante (kg). Preenchidos pelo ERP a partir do pedido, e editáveis: código do cliente, valor do pedido, data de emissão
da nota e número da nota (`pedidos_info_erp`: codigo_cliente, valor, emissao, nota_fiscal; se o pedido não estiver lá,
usa o valor de `base_data`). Pedido sem nota (cancelado, DI...) ou anterior a 01/05/2026 fica para preencher à mão; a tela
avisa. Campo de data com ícone do calendário claro e uma linha clara separando o texto do ícone (classe cm-data, mesmo padrão do devol-data; também no campo de data da janela Editar ocorrência). Campo OBRIGATÓRIO "Evidência enviada por foto? Sim/Não" (dois botões, nada marcado por padrão; grava evidencia_foto true/false; a lista mostra a coluna, — nos lançamentos sem o dado). Pedido CANCELADO no ERP (situação CA) mostra um aviso vermelho junto do nome do cliente, SEM bloquear (no ERP há 447 pedidos CA que já tinham nota emitida: pode haver crédito em pedido faturado e depois cancelado). Lista o histórico (500 mais recentes) com total de crédito.
TABELA NOVA (ESTRUTURA DE BANCO, quem cria é o Daniel; sem RLS): `credito_manual_historico`
  id uuid primary key default gen_random_uuid(), codigo_cliente text, pedido text not null, valor_credito numeric(12,2)
  not null, valor_pedido numeric(12,2), data_emissao date, numero_nota text, peso_faltante numeric(12,3),
  criado_em timestamptz not null default now(), criado_por text, evidencia_foto boolean.
  (se a tabela JÁ foi criada sem a última coluna: alter table public.credito_manual_historico add column evidencia_foto boolean;)
Publicada em 29/10 por decisão do Gabriel, com a tabela ainda NÃO encontrada no banco na hora da publicação (a aba só aparece para admin). Sem a tabela, a aba abre e avisa "tabela ainda não existe"; salvar mostra aviso claro. Nada foi gravado no banco.
Dinheiro: lança valores de crédito (só registro/histórico, sem pagamento nem cálculo financeiro). Avisar o Daniel antes de
publicar (estrutura de banco + valores em R$).
Testes: `node check.js` ok; 43 testes de lógica (parser de valores, preenchimento automático, corrida de buscas, validações,
payload do POST, tabela inexistente, lista, escape de HTML). Testes antigos t3/t4/r/t6 falham igual na main (faltava o
`_ic` no ambiente de teste), não por esta mudança. Sem teste com a tabela real (ainda não existe).
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: Daniel criar a tabela; teste visual do Gabriel em localhost; decidir quem mais vê a aba (hoje só admin).
## 2026-10-26, Gabriel: botão "Editar" nas ocorrências de Distribuição (Lançamento) — v4.89.79
Onde: `index.html`: `renderOcorrenciasLanc` (botão "✏️ Editar" abaixo de "Marcar Resolvida", também nas resolvidas) e
funções novas `_podeEditarOcorrencia`, `editarOcorrenciaLanc`, `salvarEditarOcorrencia`, `fecharEditarOcorrencia`,
`_eoDiaBRT` (logo antes de "ABAS LANÇAMENTO"). `APP_VERSION` e `version.json`: 4.89.78 → 4.89.79.
Por quê: pedido do Gabriel: poder editar ocorrências já lançadas. Quem vê o botão: usuários admin e o perfil
"Devolução" (chave `devolu__o`, hoje 1 usuário). Os outros perfis não veem.
O que edita (janela própria, tema claro/escuro): motivo, rota, observação, data da ocorrência e a QUANTIDADE de cada
produto devolvido. NÃO troca pedido, nem total/parcial, nem produtos (primeira versão, "aos poucos"). Só envia ao banco o
que mudou: motivo novo atualiza `motivo_id`, `motivo_nome` e `tipo` (mesma regra do registro: vem do impacto no OTIF do
motivo); data nova grava meio-dia de Brasília; quantidade nova atualiza o item, a `quantidade` da ocorrência e, só se os
itens tiverem valor unitário, `valor_total`/`valor_devolvido` (os lançados desde 18/09 não têm preço: não mexe). Se
falhar no meio, os itens já alterados voltam à quantidade original.
Dados em produção: faz PATCH em `ocorrencias_distribuicao` e `ocorrencias_distribuicao_itens` (só linhas da ocorrência
aberta; nenhum DELETE, nenhuma coluna/tabela nova). NÃO há histórico do valor anterior (guardar "editado por/em" exigiria
coluna nova: precisa falar com o Daniel antes). A permissão é só da tela (tabelas sem RLS, como o resto do sistema).
Testes: `node check.js` ok; 43 testes de lógica (permissões, botões, só o que mudou vai ao banco, validações, desfazer em
caso de falha) e regressão passando. Não testado com login real (não tenho acesso): teste visual do Gabriel.
Como desfazer: `git revert` do commit desta entrada (edições já salvas pelo botão ficam como estão no banco).
Pendente/risco: teste visual em localhost (como admin e, se possível, com o usuário do perfil Devolução); decidir se
entra edição de pedido/total-parcial/produtos e se o Daniel aprova guardar quem editou e quando.
## 2026-10-26, Gabriel: gráfico de linhas por tipo de unidade volta ao Dashboard Devolução, com balão protegido — v4.89.78
Onde: `index.html` e `version.json` (4.89.77 → 4.89.78). Mescla a branch `gabriel/dashboard-devolucao-filtro-setor`
(commits 7d36f5b, e1338b1, 7bd77c5: gráfico "Devoluções por tipo de unidade", 4 linhas + "Outros", botões Dia/Semana,
detalhes na entrada de 27/10 logo abaixo) sobre a main com a proteção dos balões da v4.89.77. Único conflito: este
arquivo de registro (mantidas as duas entradas).
Causa do erro do Log ("Cannot read properties of undefined (reading 'dataIndex')"): ACHADA e REPRODUZIDA com mouse real
no Chart.js 4.4.1. O gráfico de linhas esconde do balão os valores zero (`filter: item.raw > 0`); ao passar o mouse
num dia sem nenhuma devolução, a lista do balão vem VAZIA e `title: c => ...c[0].dataIndex` estoura. Esse era o
gatilho que eu não tinha achado na v4.89.77 (que só protegeu as barras).
Correção: `title`, `afterLabel` e `footer` do gráfico de linhas devolvem texto vazio quando não há item. Testado: o
código sem proteção gera o erro ao passar o mouse nos dias zerados; o protegido não gera nenhum.
Testes: `node check.js` ok; testes de lógica e de dados reais do dashboard (linhas, barras, setor, datas) e de
regressão passando.
Como desfazer: `git revert` do commit desta entrada (volta a v4.89.77, sem o gráfico de linhas).
Pendente/risco: teste visual do Gabriel em localhost (passar o mouse em dias com e sem devolução, Dia/Semana, trocar
datas, clicar na rosca) e conferir o Log de Erros antes de publicar.
## 2026-10-26, Gabriel: proteção dos balões (tooltip) dos gráficos de barras contra lista vazia — v4.89.77
Onde: `index.html`: Dashboard Devolução, função `barras()` (callbacks `title` e `afterLabel` do balão); mesma proteção em
dois balões de outras telas que assumiam `items[0]`: gráfico de pedidos por placa (`title` e `footer`, `totaisPorPlaca`)
e o footer "Atendimento" (`semData`). Só retornam texto vazio quando não há item; nada mais mudou. `APP_VERSION` e
`version.json`: 4.89.76 → 4.89.77.
Por quê: Log de Erros (dash-devolucao, 26/10, 4 ocorrências no localhost): "Cannot read properties of undefined
(reading 'dataIndex')" no `title` do balão, que assumia que a lista do balão nunca vem vazia.
Reprodução: NÃO consegui reproduzir. Numa página isolada (Chart.js 4.4.1, mesmas opções, mouse parado sobre a barra,
gráfico redesenhado com menos itens e com zero itens) o erro não aparece, nem com o código antigo. A linha do erro
(25904) não bate com a main, então o gatilho provável é um rascunho local não enviado. Confirmado só que o callback
antigo estoura com lista vazia e o novo devolve texto vazio. Por isso NÃO adiei o redesenho com `setTimeout` (só se a
reprodução apontasse para isso). Se o erro voltar no site publicado, anotar aqui e investigar o gatilho.
Dados: nada no Supabase foi lido ou alterado; erros do Log não foram marcados como resolvidos.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: teste visual do Gabriel em localhost (passar o mouse nas barras, mudar datas, clicar na rosca,
Limpar filtros) e conferir o Log de Erros antes de publicar.
## 2026-10-26, Gabriel: publicação do Dashboard Devolução (setor + barras), SEM os gráficos de linha — v4.89.76
Onde: `index.html` e `version.json` (4.89.75 → 4.89.76; `APP_VERSION` igual). Entram: clique no setor filtra os
motivos, correção do erro no clique da rosca, tabelas removidas de baixo das roscas, barras por conferente (Armazém) e
por vendedor (entradas já registradas abaixo, de 24/10 e 26/10).
Por quê: decisão do Gabriel: os gráficos de linha (por dia e por tipo de unidade) ficam em stand by, precisam de mais
trabalho. Eles continuam só na branch `gabriel/dashboard-devolucao-filtro-setor` (commits 7d36f5b, e1338b1, 7bd77c5) e
as entradas de 27/10 delas NÃO foram publicadas; ao retomar, mesclar essa branch de novo na main.
Método: branch nova `gabriel/devolucao-sem-linhas` a partir da main (já com 4.89.75 do Cargas Pendentes), mesclando o
commit 989b4cc; único conflito foi a versão (resolvido para 4.89.76). `node check.js` ok; conferido que o código das
linhas não está no arquivo.
Como desfazer: `git revert` do commit de mesclagem desta entrada.
Pendente/risco: conferir o site publicado depois do deploy do Pages.
## 2026-10-27, Gabriel: Dashboard Devolução — gráfico de linhas "Devoluções por tipo de unidade"
Onde: `index.html`: no markup, linha `devol-grid3` (largura toda) com o gráfico, legenda própria, botões "Dia / Semana"
e nota; em `carregarDashDevolucao` (busca dos itens devolvidos e da unidade de venda de cada item); em
`renderDashDevolucao` (agrupamento e desenho); estado/funções `_devolItens`, `_devolRefPorPedido`, `_devolPedidosRef`,
`_devolGranul`, `DEVOL_UNID_TRECHO`, `_devolTipoUnidade`, `DEVOL_SERIES_UNID`, `devolGranul`. Mesma versão (4.89.74,
ainda não publicada).
Por quê: pedido do Gabriel: uma linha para cada tipo de unidade (Saco, Caixa, Pacote, Fardo), no lugar do gráfico
"Devoluções por dia". Os demais tipos (Milheiro, Quilo, Unidade, não classificados...) entram numa linha cinza
"Outros"; o balão mostra quais. Cada linha está na unidade do seu tipo (sacos, caixas...), então as alturas não se
comparam entre linhas. Dia = data da ocorrência (fuso de Brasília); "Semana" agrupa de segunda a domingo. Eixo
contínuo (períodos vazios = 0). Respeita o filtro de datas; não depende do setor clicado nas roscas. Só o ponto mais
alto leva o número escrito; o balão mostra o período, as quantidades e o nº de ocorrências.
Classificação: a unidade vem da referência do item no ERP (pedidos_itens_erp.referencia), pelo primeiro trecho
("CX C/16PCT" = Caixa, "SC C/20KG" = Saco, "FD C/2PCT" = Fardo, "PCT..." = Pacote; "P/X" vale X). Mesmas regras da aba
Regras do Excel "Devolucoes_por_tipo_de_unidade" entregue ao Gabriel. Ocorrência sem itens detalhados (as antigas) e
com data impossível (ano 0026) ficam fora; a nota embaixo avisa. Removido o seletor antigo "Caixas / Todos os volumes".
Dados (só leitura): ocorrencias_distribuicao_itens e pedidos_itens_erp (referências em lotes de 60 pedidos, guardadas
na sessão). Nenhuma coluna nova, nenhum dado alterado.
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: teste visual do Gabriel em localhost antes de publicar. A busca de referências cresce com o nº de
ocorrências (o cache de sessão ajuda).

## 2026-10-26, Gabriel: Dashboard Devolução — barras por conferente (Armazém) e por vendedor
Onde: `index.html`: no markup, nova linha `devol-grid2` com 2 cards; em `carregarDashDevolucao` (colunas novas na
leitura de ocorrências + busca do vendedor dos pedidos); em `renderDashDevolucao` (desenho das barras); estado
novo `_devolPedVend`, `_devolNomeVend`, `DEVOL_MOTIVOS_VENDEDOR`, `_devolEhMotivoVendedor`. Mesma versão (4.89.74,
ainda não publicada).
Por quê: pedido do Gabriel. (1) "Erros por conferente": barras HORIZONTAIS com as ocorrências cujo motivo é do
setor Armazém (Falta no Carregamento, Inversão no Carregamento, Sobra de Produto), por conferente. (2) "Erros por
vendedor": barras VERTICAIS só das ocorrências com os motivos Forma de Pagamento Incorreto, Pedido Digitado com a
Quantidade Incorreta e Pedido Duplicado - Comercial (comparados pelo nome do motivo), por vendedor do pedido.
Ambos respeitam o filtro de datas; clicar num setor nas roscas NÃO mexe neles. Número escrito no fim de cada barra;
o balão do vendedor detalha por motivo. Mais de 15 vendedores: 14 maiores + "Outros (n vendedores)" em cinza.
De onde vêm os dados (só leitura): conferente = coluna `conferente` da própria ocorrência (as buscas de reserva
por pedido em `conferencia_pedidos` e por carga em `atribuicoes_armazem` não acharam nada nas ocorrências do
Armazém); vendedor = `pedidos_info_erp.vendedor` (código; reserva `base_data.vendedor_cod`) e o nome vem de
`usuarios` (perfil vendedor, `codigo_vendedor`). Buscas só dos pedidos dos 3 motivos, em lotes de 150. Nenhuma
coluna nova e nenhum dado alterado.
Atenção aos dados (leitura de 26/10): das 16 ocorrências do Armazém, só 6 têm conferente gravado (3 de Jacson Alves
da S. Lima, 3 de Jaqueline Lopes da Silva); as outras 10 aparecem como "Sem conferente registrado" (barra cinza).
Os 21 pedidos dos 3 motivos têm vendedor (12 vendedores, todos com nome no cadastro).
Como desfazer: `git revert` do commit desta entrada.
Pendente/risco: teste visual do Gabriel em localhost antes de publicar. Conferido numa tela de teste com o código
real e dados reais.

## 2026-10-24, Gabriel: Dashboard Devolução — clicar num setor filtra os motivos de devolução
Onde: `index.html`: `renderDashDevolucao` reescrita (mesma tela, agora com seleção), funções novas
`devolSelecionarSetor` e `devolLimparSetor`, estado `_devolSetorSel`; no markup, título/subtítulo dinâmicos e o
botão "Limpar filtros" do card "Motivos de devolução". `version.json` e `APP_VERSION` 4.89.73 → 4.89.74.
Por quê: pedido do Gabriel. Clicar numa fatia de "Motivos por setor" (ou na legenda, ou na linha da tabela) mostra
no gráfico "Motivos de devolução" só os motivos daquele setor; o título vira "Motivos de devolução — Comercial",
o subtítulo diz quantas ocorrências são do setor, e as porcentagens passam a ser sobre o total do setor (somam
100%). A rosca de setor continua com todos os setores: a fatia escolhida sai do anel e as outras esmaecem. Clicar
de novo na mesma fatia, ou em "Limpar filtros", volta ao total. "Sem motivo" também seleciona. A seleção convive
com o filtro de datas (se o setor não tem ocorrência no período novo, a seleção é solta) e zera ao reabrir a aba.
Cada motivo mantém a mesma cor com e sem filtro. Só leitura: nenhuma consulta nova, nenhum dado alterado.
Como desfazer: `git revert` do commit desta entrada.
Erro meu, achado no teste local do Gabriel e corrigido antes de publicar (nunca foi pra `main`): o 1º commit desta
entrada (9ac4e33) redesenhava as roscas DENTRO do onClick do próprio gráfico; o Chart.js seguia tratando o clique
num gráfico já destruído e lançava "Cannot read properties of undefined (reading 'handleEvent')", que o Log de Erros
registrou como "Script error." (JS Error, página dash-devolucao, usuário Gabriel, 23/10 10:57 e 10:58, versão
4.89.74, localhost:8080). Correção: o redesenho roda depois do clique (setTimeout 0). Conferido no navegador com
clique de verdade: sem nenhum erro. Esses 2 registros no Log de Erros são do teste; o Gabriel pode marcá-los como
resolvidos pelo botão da própria tela.
Também (pedido do Gabriel, pra aproveitar o espaço): saíram as tabelas com quantidade e % que ficavam embaixo das
duas roscas, e o gráfico ficou mais alto (280 → 340 px). A % continua escrita em cada fatia e a quantidade aparece
no balão ao passar o mouse; a seleção de setor segue pela fatia e pela legenda à direita. Efeito conhecido: os
motivos que ficam dentro de "Outros" deixaram de aparecer listados em algum lugar (antes estavam na tabela).
Pendente/risco: teste visual do Gabriel em localhost antes de publicar. Conferido numa tela de teste com o código
real e dados reais, com clique de verdade na fatia.

## 2026-10-23, Gabriel: nova aba "Dashboard Devolução" em Análise (duas roscas)
Onde: `index.html`: item novo no menu Análise (`data-page="dash-devolucao"`, depois do Gerot); página
`page-dash-devolucao`; `showPage` (rota nova); funções novas `carregarDashDevolucao`, `renderDashDevolucao`,
`_devolSetorDe` e as constantes `DEVOL_*`; permissão: `PAGINAS`, `PAGINAS_GRUPOS` e as listas padrão de
`PERFIS_PADRAO_SISTEMA` de adm_distribuicao, exped_admin e adm_armazem (admin vê tudo). `version.json` e
`APP_VERSION` 4.89.72 → 4.89.73.
Por quê: pedido do Gabriel. Duas roscas com as ocorrências de Distribuição › Ocorrências: (1) motivos por setor
(Armazém, Distribuição, Comercial, Mercado, Logística, mais "Sem motivo") e (2) motivos de devolução (os 5 maiores
+ "Outros"; a tabela embaixo lista todos). Período = campos "Data inicial" e "Data final" (pedido do Gabriel, no
lugar do seletor de período); vazio = sem limite, as duas pontas são inclusivas, a data da ocorrência é a de
Brasília, intervalo invertido mostra aviso, botão "Limpar datas" aparece quando há data. Com data no filtro,
ocorrência de data impossível (ano 0026) fica de fora; sem filtro, conta no total. Tooltip com quantidade e %.
Os campos de data usam `color-scheme` escuro (claro no tema claro) pra o ícone do calendário aparecer branco, e
não preto, no tema escuro. Só nesses dois campos; os outros campos de data do app não foram mexidos.
Formato (pedido do Gabriel, referência de um gráfico do Power BI): rosca grossa, só a PORCENTAGEM (2 casas) de
cada fatia escrita fora do anel com linha de ligação, legenda (bolinha + nome) à direita, sem número no centro
(o total fica no topo); a tabela com quantidades continua abaixo de cada rosca. Rótulos vizinhos são afastados
pra não se sobrepor. Conferido numa tela de teste com o código real e os dados reais, no tema escuro e no claro.
Cores: paleta categórica validada (script de validação passou nos dois temas, nas superfícies reais do app);
cada setor tem sempre a mesma cor; rosca com no máximo 6 fatias.
Só LEITURA: lê `ocorrencias_distribuicao` (id, motivo_id, motivo_nome, criado_em) e `motivos_devolucao` (id, nome,
setor). Nenhuma coluna nova, nenhum dado alterado, sem dinheiro.
Observação de dado: existe uma ocorrência com a data de registro no ano 0026 (erro de digitação); com data no
filtro ela fica de fora, e sem filtro conta no total. Não corrigi (seria alterar dado de produção).
Publicado na `main` em 2026-10-23 (commits ee4a596, b4f7b42, cba7d26, fc55717), versão 4.89.73. Antes: revisão do
diff (só a aba nova, a versão e as 3 listas de perfis; nenhum padrão de risco, todo texto do banco passa por
`escapeHtml`), `node check.js` ok, testes de lógica com dados reais e teste visual do Gabriel em localhost. Depois:
deploy do Pages concluído com sucesso e `index.html` do site idêntico, byte a byte, ao do commit fc55717.
Como desfazer: `git revert fc55717 cba7d26 b4f7b42 ee4a596` (nessa ordem) e subir `version.json`/`APP_VERSION`.
Pendente/risco: perfis com permissão customizada em Cadastro › Perfis podem precisar marcar a página nova.

## 2026-10-21, Gabriel: Ocorrências (Distribuição) — selo em destaque mostra o setor do motivo
Onde: `index.html`: `_renderOcorrenciasGeneric` (selo ao lado de "Pedido #..."), `carregarOcorrenciasDistrib`
(lê `motivos_devolucao` uma vez por carga da lista, só `id,nome,setor`), variável nova `_ocorrSetorPorMotivo`.
`version.json` e `APP_VERSION` 4.89.71 → 4.89.72.
Por quê: pedido do Gabriel. O primeiro selo mostrava o tipo de OTIF (Inversão, Falta, Erro do Vendedor...);
agora mostra o setor do motivo (📦 Armazém, 💼 Comercial, 🏪 Mercado, 🚚 Distribuição, 🚛 Logística), com os
mesmos nomes do select do formulário. O segundo selo (↩️ nome do motivo) continua igual.
Ocorrência sem motivo gravado (ou com motivo que não existe mais) mantém o selo de tipo, pra não ficar sem nada.
Setor vem do cadastro de motivos (por `motivo_id`, e pelo nome quando não há id): nenhuma coluna nova e nenhum
dado alterado. Na leitura de 20/10: 83 das 86 ocorrências resolvem setor; 3 não têm motivo e ficam com o tipo.
O campo `tipo` continua sendo gravado e usado normalmente pelo OTIF; só deixou de aparecer nesse selo.
Sem dinheiro, pagamento nem banco estrutural.
Como desfazer: `git revert` do commit desta entrada.
Publicado na `main` em 2026-10-21 (commit be599cc), versão 4.89.72. Antes: `node check.js` ok, testes de lógica
fora do navegador e teste visual do Gabriel em localhost ("tudo certo"). Depois: deploy do Pages concluído com
sucesso e `index.html` do site idêntico, byte a byte, ao do commit be599cc.
Como desfazer: `git revert be599cc` e subir `version.json`/`APP_VERSION`.
Pendente/risco: nenhum conhecido.

## 2026-10-20, Gabriel: Absenteísmo — botão "Limpar filtros" nas barras semanais e mensais
Onde: `index.html`: `renderRelatorioAbsenteismo` (cabeçalho EVOLUÇÃO SEMANAL), `_renderCardVisaoAnualPercentual`
(cabeçalho EVOLUÇÃO MENSAL), helper novo `_absBtnLimparFiltros`, e `baixarImagemRelatorio` (a linha
`ignoreElements`, para o botão não sair na imagem exportada pra slide). `version.json` e `APP_VERSION`
4.89.70 → 4.89.71.
Por quê: pedido do Gabriel, complemento da seleção múltipla. O botão "✕ Limpar filtros" aparece ao lado de
EVOLUÇÃO SEMANAL/MENSAL só quando há barra selecionada, remove a seleção e volta pro mês/ano inteiro.
Vale em todas as abas de Absenteísmo, inclusive Distribuição. Outras Visões Anuais (Frotas, Custo etc.)
não mudam. O link "✕ ver mês/ano inteiro" do card da direita continua existindo.
Sem mudança em dado do Supabase. Sem dinheiro, pagamento nem banco.
Como desfazer: `git revert` do commit desta entrada.
Publicado na `main` em 2026-10-20 (commit 6fc08c6), versão 4.89.71. Antes: `node check.js` ok, testes de
lógica fora do navegador e teste visual do Gabriel em localhost (o botão só aparece com barra selecionada,
por projeto; o Gabriel chegou a testar sem selecionar e achou que faltava). Depois: deploy do Pages concluído
com sucesso e `index.html` do site idêntico, byte a byte, ao do commit 6fc08c6.
Como desfazer: `git revert 6fc08c6` e subir `version.json`/`APP_VERSION`.
Pendente/risco: nenhum conhecido.

## 2026-10-20, Gabriel: Absenteísmo — seleção de várias semanas e meses nas barras (Ctrl/Shift+clique)
Onde: `index.html`, abas Absenteísmo Expedição, Receb./Armazenagem e Armazém (mesmo código).
Barras semanais: `carregarPainelAbsArea`, `_toggleSemanaAbsInd` (e wrappers `_toggleSemanaAbsInd_abs_*`),
`renderRelatorioAbsenteismo`, `_listarColaboradoresOcorrenciaAbs`, `_calcDiaSemanaMaisOcorrencias`.
Barras mensais (Visão Anual): `_toggleMesAbsAno` (e wrappers), `_renderBarrasMensaisAno`,
`_renderCardVisaoAnualPercentual`, `carregarPainelAbsAreaAno`, `_calcAbsenteismoAno` (porMes ganhou `diasTrab`).
Helpers novos: `_absSelArr`, `_absSelToggle` (regra única), `_absResumoMesesSel`.
`version.json` e `APP_VERSION` (index.html) 4.89.69 → 4.89.70.
Erro meu, corrigido antes de publicar (só existiu na branch, nunca na `main`): o commit 2ecd6c2 apagou
sem querer a linha que inicializa `window._absAnoMesSelPorPrefixo`, e a Visão Anual mostrava "Cannot read
properties of undefined (reading 'abs-exp')"; também faltou subir `APP_VERSION`, e o app mostrava o aviso
"Nova versão 4.89.70 disponível" sem parar. Achado no teste local do Gabriel; correção no commit seguinte.
Por quê: pedido do Gabriel, comportamento parecido com o Power BI. Clique = uma semana (como antes);
Ctrl/Cmd+clique soma ou tira uma semana; Shift+clique pega o intervalo. Barras fora da seleção ficam
esmaecidas. Com 2+ semanas, COMPOSIÇÃO, lista de colaboradores e gráfico por dia da semana somam só
essas semanas; o percentual é ponderado (faltas+atestados ÷ dias trabalhados somados), não a média.
ACUMULADO NO MÊS continua sempre o mês inteiro. Sem botão para tablet/TV, por decisão do Gabriel.
Na Visão Anual, vários meses somam faltas, atestados e dias da semana; o percentual é ponderado pelos
dias trabalhados; ACUMULADO NO ANO continua sempre o ano inteiro.
A aba Distribuição NÃO foi alterada (semana e mês continuam um por vez). Outras Visões Anuais (Frotas etc.) idem.
Sem mudança em dado do Supabase: só leitura, nenhuma tabela ou coluna alterada.
Como desfazer: `git revert` do commit desta entrada.
Publicado na `main` em 2026-10-20 (commits 3b36611, 2ecd6c2, d1aecb4), versão 4.89.70. Antes: `node check.js`
ok, testes de lógica fora do navegador e teste visual do Gabriel em localhost. Depois: deploy do Pages concluído
com sucesso, e o `index.html` do site é idêntico, byte a byte, ao do commit d1aecb4 (versão 4.89.70 no ar).
Como desfazer tudo: `git revert d1aecb4 2ecd6c2 3b36611` (nessa ordem) e subir `version.json`/`APP_VERSION`.
Pendente/risco: nenhum conhecido. A Distribuição ficou de fora de propósito.
Sem dinheiro, pagamento nem banco, então não exige aviso prévio ao Daniel.

## 2026-10-15, Gabriel: regras de publicação definidas pelo Daniel (opção A)
Onde: processo de trabalho, não há mudança de código. Resposta do Daniel, repassada pelo
Gabriel no chat (o texto original não está neste repositório).
Regra: pode publicar direto na `main`, desde que (1) `node check.js` passe antes de cada
publicação, (2) cada mudança seja registrada aqui com commit e motivo, e (3) depois de
publicar, confira que o site abriu e que a tela mexida funciona.
Avisar o Daniel ANTES de publicar se mexer em pagamento, dinheiro, estrutura do banco ou
apagar dados em massa. Edge Functions: avisar antes, ele libera deploy e secrets pelo painel.
Supabase: acesso ao projeto ainda a definir pelo Daniel; até lá, só a chave `anon` do app.
Como desfazer: não se aplica (é regra de processo).
Pendente/risco: `git revert` desfaz código, não dado. Antes de UPDATE/DELETE em produção,
salvar a linha original e anotar aqui.

## 2026-10-15, Gabriel: acesso configurado e este registro criado
Onde: este arquivo e uma linha de aviso no topo do `CLAUDE.md` apontando para ele. Nenhum código nem dado do Supabase foi alterado. Teste de escrita no
GitHub feito com a branch `gabriel/teste-acesso`, já apagada do remoto.
Por quê: abrir o registro de autoria do Gabriel.
Como desfazer: apagar este arquivo.
Pendente/risco: convite ao projeto Supabase `hiydkyslgiomdyginfdx` ainda depende do Daniel.
