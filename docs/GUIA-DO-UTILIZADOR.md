# Guia do utilizador

Este guia percorre a aplicação ecrã a ecrã. As imagens mostram o CodeManager a analisar o seu próprio código-fonte
(o histórico da evolução é de demonstração).

- [Para que serve](#para-que-serve)
- [Primeiros passos](#primeiros-passos)
- [Projeto](#projeto)
- [Mapa](#mapa)
- [Checklist](#checklist)
- [Painel](#painel)
- [Plano (documento .md)](#plano-documento-md)
- [Exportar e imprimir](#exportar-e-imprimir)
- [Tema claro e escuro](#tema-claro-e-escuro)
- [Atalhos e pequenos truques](#atalhos-e-pequenos-truques)
- [Onde ficam os dados](#onde-ficam-os-dados)
- [Resolução de problemas](#resolução-de-problemas)

## Para que serve

O CodeManager ajuda a **rever e acompanhar um projeto Delphi**. Lê as units (`.pas`), os programas (`.dpr`) e os
pacotes (`.dpk`) de uma pasta e mostra-te:

- a **estrutura**: pastas → ficheiros → métodos (o **Mapa**);
- uma **checklist de revisão**: marcar o que já reviste, o que compila, o que passou no Sonar, o que é prioritário;
- um **painel** com o progresso e a distribuição do código, incluindo a evolução ao longo dos dias;
- opcionalmente, um **plano em Markdown** com o que o projeto *deveria* ter, para ver o que falta e o que sobra.

Nada do que fazes altera os ficheiros do teu projeto: a aplicação só os lê.

## Primeiros passos

1. Abre a aplicação. Na página **Projeto**, dá um nome ao projeto e escolhe a **pasta raiz** (o botão da pasta
   ao lado do campo abre o seletor).
2. Carrega em **Analisar projeto**. A barra mostra o avanço e, no fim, o resumo («Análise concluída: …»).
3. Vai ao **Mapa** para explorar, à **Checklist** para rever e ao **Painel** para ver o conjunto.

O progresso grava-se sozinho (cerca de meio segundo depois de cada alteração). Podes ter **vários projetos**,
cada um com o seu progresso.

![Página Projeto](images/01-projeto.png)

## Projeto

É aqui que configuras e analisas.

| Campo / botão | Para que serve |
|---|---|
| **Projetos** (lista à esquerda) | Os teus projetos. Clica num para o abrir; **Novo projeto** cria outro. |
| **Nome do projeto** | Aparece nos títulos, nos ficheiros exportados e na lista. |
| **Localização do projeto** | A pasta raiz a analisar (inclui subpastas). |
| **Pasta onde guardar as páginas HTML** | Destino do «Exportar mapa/checklist (HTML)». |
| **Ou um repositório do GitHub** | Opcional, só leitura. Ver [Repositório do GitHub](#repositório-do-github). |
| **Documento do plano (.md)** | Opcional. Ver [Plano](#plano-documento-md). |
| **Pastas a ignorar** | Nomes de pastas separados por vírgulas. Em branco usa as predefinidas: `.git`, `.svn`, `.hg`, `modules`, `bin`, `out`, `__history`, `__recovery`, `node_modules`. |
| **Abrir a página no navegador depois de exportar** | Abre o HTML assim que é gerado. |
| **Acompanhar alterações na pasta do projeto** | Reanálise automática quando gravas ficheiros. Ver [abaixo](#acompanhar-alterações). |
| **Atualizar do GitHub** | Volta a obter a última versão do repositório e reanalisa. |
| **Analisar projeto** | Lê a pasta (e o plano, se houver). Corre em segundo plano. |
| **Exportar mapa / checklist (HTML)** | Gera as páginas offline. |
| **Fechar projeto como finalizado** | Marca o projeto como terminado: aparece um selo na janela e no mapa exportado. Volta a abrir com **Reabrir projeto**. |
| **Remover projeto** | Tira-o da lista e apaga o progresso e o histórico guardados. Os ficheiros do projeto não são tocados. |

Enquanto o projeto não tem análise, a lista mostra os **Primeiros passos**.

### Idioma

O cartão **Idioma**, no topo da página, muda a aplicação entre **Português**, **English**, **Français** e
**Deutsch**; a interface reconstrói-se logo, e os relatórios exportados (Markdown, CSV, relatório de dependências e as páginas HTML do mapa e da checklist) passam a seguir o idioma escolhido (o relatório de dependências em HTML também se pode trocar de idioma na própria página). Na
primeira execução usa o idioma do Windows (português, francês ou alemão; qualquer outro usa o inglês).

### Repositório do GitHub

Em vez de uma pasta, podes indicar um repositório do GitHub (`https://github.com/dono/repo`, `dono/repo`,
`git@github.com:dono/repo` ou um endereço `…/tree/ramo/pasta`). O CodeManager clona só a **última versão**
(`--depth 1`) para uma cache própria em `%APPDATA%\CodeManagerepos` e analisa-a como qualquer outra pasta. Só
clona de `github.com`, **nunca escreve** no repositório remoto nem nas tuas pastas, e a cache é apagada quando
removes o projeto. **Atualizar do GitHub** traz a versão mais recente. Precisas do Git instalado.

### Acompanhar alterações

Liga **Acompanhar alterações na pasta do projeto** e deixa o CodeManager aberto enquanto trabalhas no IDE. Quando
gravas, crias, apagas ou mudas o nome a uma unit (ou a uma pasta), a aplicação volta a analisar **só o que mudou** e
atualiza o Mapa, a Checklist e as estatísticas sem perderes o scroll nem as pastas abertas. Os ficheiros e métodos
novos ou alterados ficam realçados durante alguns segundos.

> Vê o que está **gravado em disco**, não o texto por gravar no editor. Se alterares o documento do plano, é preciso
> voltar a carregar em **Analisar projeto**.

## Mapa

A árvore do projeto: **pastas → ficheiros → métodos**.

![Mapa com o cruzamento plano × código](images/03-mapa-plano.png)

- **Pesquisa** no topo (atalho: tecla `/`): filtra por pasta, ficheiro ou método.
- Clica no **pill** com o número de métodos (`35 métodos`) para abrir ou fechar os métodos de um ficheiro. Os botões
  **Expandir tudo**, **Colapsar tudo**, **Abrir métodos** e **Fechar métodos** fazem-no de uma vez.
- As caixas **C** (*Compila*) e **S** (*Sonar*) assinalam, por ficheiro ou por método, que compila sem erros e que
  passou na análise do SonarQube.
- À direita de cada método vês as **linhas de código** (`74 l`), a **complexidade ciclomática** (`cx 18`), a
  **complexidade cognitiva** (`cg 25`), os **parâmetros** (`p 3`) e o **aninhamento** (`n 2`; os três últimos só
  aparecem quando não são zero); a dica mostra-os por extenso. Ver [Linhas e complexidade](#linhas-e-complexidade-dos-métodos).
- Passa o rato por cima de um nome ou assinatura cortado com «…» para ver o texto completo.
- A coluna da direita mostra as **estatísticas** (e a cobertura do plano, se houver) e as ações de **exportar e
  imprimir** a estrutura.

### Linhas e complexidade dos métodos

![Linhas e complexidade no Mapa](images/10-mapa-metricas.png)

Cada método com corpo mostra duas medidas, calculadas só a partir do código (nada é compilado):

| Medida | O que conta |
|---|---|
| **Linhas** (`l`) | As linhas com código, do cabeçalho ao `end` final. Não conta linhas em branco nem de comentários; inclui as rotinas aninhadas. |
| **Complexidade** (`cx`) | Complexidade ciclomática: 1 + o número de decisões do próprio corpo (`if`, `while`, `for`, `repeat`, `case`, handlers `on … do`, `and`, `or`). Os métodos anónimos contam para a rotina que os contém; as rotinas aninhadas têm a sua própria. |

A cor da complexidade avisa: **até 10** é simples (cinzento), **11 a 20** é moderada (âmbar) e **mais de 20** é alta
(vermelho). Métodos só declarados na interface, `forward` ou `external` não têm medida.

A **complexidade cognitiva** (`cg`) mede o esforço de **ler** o método, e não apenas quantos caminhos tem. Segue as
regras da SonarSource, aproximadas ao nível dos símbolos:

- cada `if`, `while`, `for`, `repeat`, `case`, `except` e handler `on … do` soma **1 mais o nível de aninhamento** em
  que está (um `if` dentro de um `for` dentro de um `if` soma 1 + 2 + 3);
- `else` e `else if` somam 1, sem aninhamento (uma cadeia `else if` fica «plana»);
- cada sequência seguida do mesmo `and`/`or` soma 1 (`a and b and c` = 1; `a and b or c` = 2);
- os métodos anónimos aumentam o aninhamento do que têm lá dentro;
- o `else` de um `case`, o `finally` e o `with` não somam; a recursão não é contada.

Fica âmbar a partir de **16** e vermelha acima de **25** (o Sonar avisa a partir de 15). Dois métodos com a mesma
complexidade ciclomática podem ter cognitivas muito diferentes: é a cognitiva que denuncia o código aninhado.

Ao lado, o Mapa mostra duas medidas de forma (também na dica):

- **Parâmetros:** quantos nomes o cabeçalho declara (`A, B: Integer; var C: string` são 3). Muitos parâmetros
  costumam pedir um registo ou um objeto.
- **Aninhamento:** o máximo de blocos abertos dentro do corpo (`begin`, `try`, `case`, `repeat`, `asm`), sem contar o
  próprio corpo. Um corpo sem blocos interiores tem 0; um `if … then begin` tem 1; um `try` com um `case` lá dentro
  e tudo dentro desse `if`, 3. Não conta um `if` sem `begin`.

As duas medidas avisam pela cor, como a complexidade: os **parâmetros** ficam âmbar a partir de 5 e vermelhos acima
de 7; o **aninhamento**, âmbar a partir de 4 e vermelho acima de 5.

O CSV e o JSON exportados levam estas medidas (colunas **Parâmetros**, **Aninhamento** e **Complexidade cognitiva**;
`parameters`, `nesting` e `cognitive` no JSON). As **páginas HTML** do mapa e da checklist mostram todas
(`74 l`, `cx 18`, `cg 25`, `p 3`, `n 2`) à direita de cada método, com as mesmas cores de aviso, e a dica de cada uma diz o que significa (no idioma escolhido).

## Checklist

A página de revisão: ficheiros agrupados por pasta, com o progresso à vista.

![Checklist de revisão](images/04-checklist.png)

| Elemento | O que faz |
|---|---|
| Caixa à esquerda do ficheiro | **Concluído.** Num ficheiro com métodos é *automática*: fica concluído quando **todos** os métodos estiverem marcados (a caixa com um traço significa «por concluir»). Num ficheiro sem métodos, marcas tu. |
| Pontinho de estado | O **estado da revisão** (ver abaixo). Clica para mudar de estado. |
| Etiqueta | A **camada** (a pasta imediata). |
| ★ | **Prioridade.** O botão **Só prioritários** filtra por elas. |
| **C** / **S** | Compila / Sonar. |
| `41/41` | Métodos revistos / total. Clica para abrir os métodos e marcá-los um a um. |
| ✎ | **Nota** sobre o ficheiro (grava-se à medida que escreves). |

À direita:

- **Progresso:** o anel dos ficheiros concluídos, a barra dos métodos revistos e uma barra por camada.
- **Estado da revisão:** os quatro estados, cada um com o número de ficheiros; clica para filtrar (podes juntar vários).
- **Git:** num repositório, o commit atual e quantos ficheiros revistos mudaram desde a revisão (ver abaixo).
- **SonarQube:** só se o ativaste (ver abaixo): a *quality gate*, os problemas abertos e **Sincronizar S**.
- **Filtrar por camada:** clica nas camadas para ver só essas.
- **Ações:** expandir/colapsar, **Markdown** (copia a checklist para a área de transferência), **Exportar HTML**,
  **Exportar/Importar** o progresso (`.json`) e **Reiniciar progresso**.

O ficheiro de progresso exportado tem o mesmo formato das páginas HTML, por isso podes levar o progresso de uma
para a outra.

### Estados de revisão

![Estados de revisão na Checklist](images/11-checklist-estados.png)

Além de «concluído», cada método (e cada ficheiro sem métodos) pode estar noutros estados. Clica no **pontinho** à
esquerda para passar ao seguinte; a caixa continua a marcar «concluído».

| Pontinho | Estado | Quando usar |
|---|---|---|
| Anel cinzento | **Por rever** | Ainda não foi visto. |
| Anel com miolo âmbar | **Em revisão** | Estás a ver, ou ficou a meio. |
| Círculo vermelho com `!` | **Precisa de alteração** | Revisto, mas há algo a corrigir. |
| (a caixa marcada) | **Concluído** | Revisto e aceite. |

- Os estados são exclusivos: marcar «concluído» limpa os outros, e clicar no pontinho de um método concluído
  **reabre-o** como «precisa de alteração».
- O estado de um **ficheiro com métodos** vem deles: *concluído* se todos o estão, *precisa de alteração* se algum
  precisa, *em revisão* se algum está ou já há parte feita, e *por rever* caso contrário.
- Com um filtro de estado ativo, a lista mostra só os ficheiros e métodos nesses estados.
- O **Markdown** copiado e as exportações com estado marcam `[Em revisão]` e `[Precisa de alteração]` a seguir à
  caixa; o CSV tem a coluna **Revisão** e o JSON o campo `review` (`pending`, `inReview`, `needsChange`, `done`).
- As **páginas HTML offline** continuam a conhecer só o «concluído»: mostram o resto como por concluir, mas não o
  perdem ao exportar o progresso.

### Alterações desde a revisão (Git, Subversion e Mercurial)

Se a pasta do projeto está num repositório **Git** (com o `git` no `PATH`), numa cópia de trabalho do
**Subversion** (com o `svn` da linha de comandos no `PATH`; o TortoiseSVN só o instala se escolheres «command line
client tools») ou num repositório **Mercurial** (com o `hg` no `PATH`; o TortoiseHg instala-o), a Checklist avisa
quando um ficheiro que já revistes mudou depois disso. O sistema é descoberto pela pasta (procura-se `.git`, `.svn`
ou `.hg` do projeto para cima; ganha o mais próximo) e o resto funciona igual:

- Cada ficheiro guarda o **commit** (Git), a **revisão** (Subversion, um número como `r1234`, a da cópia de
  trabalho) ou o **conjunto de alterações** (Mercurial, o identificador completo e não o número local, que muda de
  clone para clone) em que o revistes; muda sempre que alteras o seu estado. Os ficheiros revistos
  antes desta funcionalidade ganham o commit que era o atual na hora em que os concluístes.
- Um ficheiro revisto cujo conteúdo é diferente desse commit — seja por commits novos ou por alterações ainda por
  gravar no Git — leva a etiqueta **ALTERADO**. Passa o rato pelo nome para ver os últimos commits que lhe tocaram.
- O cartão **Git** (**Subversion**, **Mercurial**) mostra o commit (ou a revisão) atual e quantos ficheiros mudaram. **Só alterados** filtra a lista;
  **Atualizar** volta a perguntar ao Git (também acontece sozinho depois de analisar, e quando o vigia deteta
  alterações); **Voltar a «por rever»** repõe esses ficheiros, depois de confirmares. Compila, Sonar, prioridade e
  notas mantêm-se.
- Voltas a rever um ficheiro (mudas-lhe o estado) e a etiqueta desaparece: a revisão passa a ser do commit atual.

O CodeManager **só lê** o repositório (`git rev-parse`, `log`, `diff`; `svn info`, `log`, `status`; `hg log`,
`status`): nunca faz
commits nem altera nada. No Subversion, «o que mudou» junta as revisões que já estão na tua cópia, depois daquela em
que reviste o ficheiro, com o que ainda não enviaste; faz `svn update` para ver o que os outros enviaram. Sem Git, Subversion nem Mercurial,
ou fora de um repositório, o cartão e as etiquetas simplesmente não aparecem.

### SonarQube (opcional)

O SonarQube é **opcional e pessoal**: cada utilizador decide se o usa, e a configuração fica nos dados dele. Enquanto
não o ativares, o CodeManager não fala com nenhum servidor e nada aparece.

![SonarQube na página Projeto](images/12-projeto-sonarqube.png)

Na página **Projeto**, no cartão **SonarQube (opcional)**:

| Campo | O que é |
|---|---|
| **Usar o SonarQube neste computador** | Liga ou desliga tudo. É uma definição tua, não do projeto. |
| **Endereço do servidor** | Por exemplo `http://localhost:5000` ou o teu servidor da empresa. |
| **Token de utilizador** | Cria-o no SonarQube em *My Account › Security*. Fica **cifrado** com a proteção de dados do Windows: só se decifra nesta conta de utilizador e neste computador. |
| **Chave deste projeto** | A `sonar.projectKey` do projeto (por exemplo `CodeManager`). É guardada por projeto; sem chave, o projeto não usa o Sonar. |

**Testar ligação** verifica o servidor, o token e a chave (com o que estiver nos campos, mesmo antes de ativares).

Com tudo configurado, a Checklist e o Mapa passam a mostrar:

- A etiqueta **Sonar N** nos ficheiros com problemas abertos, a **vermelho** se houver um bloqueante ou crítico, a
  âmbar se o pior for «maior» e a cinzento nos restantes. Passa o rato pelo nome para ver a gravidade pior.
- Na Checklist, o cartão **SonarQube** com a *quality gate* (aprovada, reprovada, com avisos), os problemas abertos,
  quantos ficheiros os têm e a hora da consulta. **Atualizar** volta a consultar (também acontece ao abrir ou
  analisar o projeto). **Sincronizar S** põe a marca «S» nos ficheiros que o Sonar analisou sem problemas abertos e
  tira-a aos que têm problemas; os que o Sonar não conhece ficam como estão (pede confirmação).

Além disso, cada consulta traz as **medidas** do SonarQube, que aparecem em vários sítios:

![Código com os problemas do SonarQube](images/15-codigo-sonar.png)

- **Mapa:** o cartão **SonarQube** com as medidas do projeto (linhas de código, cobertura de testes, duplicação,
  dívida técnica, bugs, vulnerabilidades, *code smells*, *security hotspots* e as classificações A–E de fiabilidade,
  segurança, manutenção e revisão de hotspots). A dica do nome de cada ficheiro junta as dele: cobertura, duplicação,
  dívida técnica e complexidade cognitiva.
- **Código:** ao ler um ficheiro, uma bolinha na margem marca cada linha com um problema (vermelha se for
  bloqueante ou crítica, âmbar se for «maior», azul nas restantes; um anel roxo para um *hotspot*). Apontar a margem
  mostra a mensagem. Por baixo, a lista dos problemas e hotspots do ficheiro, com o tipo, a regra e as medidas dele; um
  clique numa linha da lista leva o código a essa linha.
- **Painel:** os cartões **Cobertura de testes**, **Duplicação**, **Dívida técnica** e **Problemas abertos**, e os
  gráficos **Dívida técnica por camada** e **Ficheiros com mais dívida técnica**.

As medidas de cobertura ou duplicação que o SonarQube não tem aparecem como «—» (e não como 0 %). Os *hotspots* e as
medidas do projeto são opcionais: um servidor antigo, ou um token sem essa permissão, deixa-os de fora e o resto
continua a funcionar.

Os ficheiros associam-se pelo fim do caminho, por isso funciona quer o Sonar analise a raiz do repositório
(`src/Core/a.pas`) quer o CodeManager analise só uma subpasta (`Core/a.pas`). O CodeManager **só lê** o Sonar. As
consultas correm em segundo plano e, se o servidor estiver em baixo, o cartão diz porquê sem incomodar o resto.

## Grafo

O mapa visual das **dependências entre as units**: lê as cláusulas `uses` (da *interface* e da *implementation*) e
desenha «quem usa quem». Só contam as units do próprio projeto; as outras (`System.*`, `FMX.*`, de terceiros) ficam
contadas como *units externas*.

![Grafo de dependências](images/13-grafo.png)

- A **coluna da esquerda** tem o que ninguém usa (o programa); cada coluna seguinte fica um passo mais «por baixo».
  As cores são as camadas.
- Clica numa unit para ver os **detalhes** à direita: camada, métodos, linhas, complexidade, **usa** / **usada por**
  e a **instabilidade** (0 = muito estável, 1 = muito dependente dos outros).
- **Simplificar** esconde as ligações para as units usadas por muitas outras (voltam a aparecer ao selecionar uma
  unit); **Ajustar** enquadra o mapa todo; **− / +** afastam e aproximam. O filtro aceita nomes de unit ou de camada
  (atalho: `/`).
- **Navegar:** arrasta para mover; a **roda** aproxima e afasta em volta do cursor e, com **Shift**, desloca na
  horizontal. Depois de clicares no mapa, as **setas** deslocam, **+** e **−** aproximam e afastam, **0** ajusta o mapa,
  **Esc** larga a seleção e **Enter** abre a unit selecionada. Muito afastado, o nome de cada unit dá lugar a uma barra.
- O cartão **Ciclos** avisa quando há units que se usam em círculo.
- O **relatório de dependências** exporta-se em **HTML** (autónomo, com o mapa em SVG, tabelas ordenáveis e filtro)
  ou em **Markdown**.

![Relatório de dependências em HTML, trocado para alemão](images/20-relatorio-dependencias.png)

A página HTML nasce no idioma da aplicação, mas leva as frases em **português, inglês, francês e alemão**: os botões
**PT · EN · FR · DE** no canto superior direito trocam o texto na hora (títulos, cartões, tabelas, dicas do mapa e o
filtro), sem recarregar e sem servidor. Os nomes das units, das camadas e do projeto não se traduzem. Assim podes
enviar o relatório a quem lê noutro idioma. O Markdown continua a seguir só o idioma da aplicação.

## Classes e herança

A página **Classes** mostra o que o projeto declara: classes, interfaces e records. Para cada classe diz a **profundidade
de herança**, quantas classes herdam dela diretamente (**filhas**), quantos métodos declara e onde está.

![Classes do próprio CodeManager](images/23-classes.png)

### O que mostra

- **Profundidade:** os níveis acima da classe. `TObject` conta 0, por isso uma classe sem ancestral explícito tem 1. A
  cor segue a escala **1 a 4** normal, **5 e 6** moderada, **7 ou mais** alta: cadeias muito fundas são difíceis de
  seguir e de mudar.
- **«>=»:** se a classe herda de uma classe de fora do projeto de que o CodeManager não conhece a cadeia (um componente de
  terceiros, por exemplo), só se sabe que a profundidade é *pelo menos* essa. As classes comuns da RTL e do FMX (como
  `TComponent`, `TStringList`, `Exception` ou `TLayout`) são conhecidas e dão valores exatos.
- **Interfaces** têm a sua própria hierarquia; um tipo **record** conta-se no resumo mas não tem herança.
- A **dica** de cada linha mostra a cadeia completa de ancestrais, os descendentes e as interfaces implementadas.

### Usar a lista

- Por omissão a lista está em **árvore**: cada classe fica por baixo da sua ancestral, recuada.
- Clica nos títulos **Classe**, **Profundidade**, **Filhas** ou **Métodos** para ordenar; um segundo clique inverte e um
  terceiro volta à árvore.
- A caixa de cima filtra por nome, ancestral ou ficheiro (a tecla `/` salta para ela).
- **Duplo clique** abre o código na linha da declaração.
- **Exportar:** o botão **Markdown** grava um relatório (resumo, as mais profundas, as com mais filhas e a árvore) e o
  **CSV** uma linha por classe, com a profundidade, se é exata, as filhas, os descendentes e o ficheiro. Segue o idioma
  da aplicação.

No **Painel** há dois gráficos novos: as **classes mais profundas** e quantas classes há em cada profundidade.

## SBOM

Uma **SBOM** (*software bill of materials*, lista de materiais de software) lista o que entra no teu programa. A página
**SBOM** mostra as units de fora que o projeto usa (da Embarcadero e de terceiros), de onde vem cada uma e com que
confiança, e exporta-as nos formatos padrão. Serve auditorias e o **Cyber Resilience Act** da União Europeia, que pede
esta documentação a quem fabrica software.

![SBOM do próprio CodeManager](images/21-sbom.png)

### O que mostra

- A **lista** de componentes: a unit, a **origem** (RTL, VCL ou FMX da Embarcadero, ou de terceiros), a **licença**, a
  **confiança**, quantas units do projeto a usam e o início do SHA-256 do ficheiro. A dica de cada linha traz os
  pormenores (quem a usa, a evidência, a biblioteca e a versão, a licença, o ficheiro, o hash completo). A pesquisa
  (tecla `/`) filtra por unit, origem, biblioteca ou licença.
- O **resumo**: componentes, quantos têm ficheiro encontrado, da Embarcadero, de terceiros, do projeto, por confirmar,
  os de terceiros **sem licença conhecida** e, com mapa, os que ficam fora dele.

### De onde vem a informação

O CodeManager **não compila** nada. Parte do código-fonte:

1. As **cláusulas `uses`** (as mesmas do Grafo) dizem que units de fora o projeto usa.
2. O **`.dproj`** (procurado na pasta do projeto e nas de cima) dá o nome, a versão (`FileVersion`), a empresa, a
   configuração (a que se entrega: `Release`), a plataforma, os caminhos de procura e os espaços de nomes. As variáveis
   `$(Nome)` expandem-se com o ambiente, as **variáveis do IDE** (Ferramentas › Opções › Variáveis de ambiente) e os
   valores por omissão que o próprio `.dproj` define.
3. Cada unit procura-se nos caminhos do `.dproj`, nas **fontes do Delphi** (`source\`) e nos caminhos da biblioteca do
   IDE. A instalação do Delphi vem da variável `BDS` ou, se não existir, do registo (a mais recente). Uma unit achada
   fica com o ficheiro e o **SHA-256**; uma biblioteca copiada para a pasta do projeto (`libs\`, `modules\`) conta como
   terceiros, não como código do projeto. Só conta como **Embarcadero** o que está no `lib\` do Delphi ou nas pastas
   dela em `source\` (`rtl`, `vcl`, `fmx`, `data`, `soap`, `xml`, `internet`...). O resto da instalação é de terceiros:
   o DUnit, o DUnitX, o Indy, o Skia e o FlatBox2D (vêm com o Delphi, mas têm licença própria; no `lib\`, os seus DCU
   reconhecem-se pelo nome) e qualquer biblioteca
   que lá se ponha (`source\MinhaLib`, `Extras\`).
4. Se a configuração **deriva de outra** (no IDE, uma configuração criada a partir da `Release`), herda dela os
   caminhos, o mapa e a versão, como faz o compilador.

A **confiança** diz quanto se sabe de cada componente:

| Confiança | Quer dizer |
|---|---|
| **Forte** | o ficheiro da unit foi encontrado (e tem hash) |
| **Média** | só se conhece pelo nome, mas é uma biblioteca da Embarcadero |
| **Fraca** | só se conhece pelo nome e não se sabe de onde vem (acrescenta a pasta da biblioteca aos caminhos de procura) |

### Versões e licenças das bibliotecas de terceiros

Para cada unit de terceiros com ficheiro, o CodeManager sobe pelas pastas até achar a **raiz da biblioteca**: a primeira
pasta que tem um `boss.json`, um ficheiro de licença (`LICENSE`, `COPYING`...), um repositório (`.git`) ou que é uma
pasta do **GetIt** (`CatalogRepository\Pacote-13\1.2.0`) ou do **Boss** (`modules\nome`). Nunca sobe acima da pasta do
projeto. Daí tira:

| Dado | De onde vem |
|---|---|
| **Biblioteca** | o `name` do `boss.json` ou o nome da pasta (sem o sufixo da versão) |
| **Versão** | o `version` do `boss.json`, o `boss-lock.json` do projeto (Boss) ou o nome da pasta do GetIt (`Spring4D-2.0`, `Chart4D-13\1.2.0`) |
| **Licença** | o campo `license` do `boss.json` ou, se não diz, o **texto** do ficheiro de licença |

O texto reconhece as licenças comuns (MIT, Apache-2.0, BSD-2/3-Clause, MPL, GPL, LGPL, AGPL, ISC, Zlib, Unlicense,
Boost, EPL, CC0...) e só devolve um identificador SPDX quando as palavras o justificam. Um ficheiro de licença que não
se reconhece aparece como **«Ver LICENSE»** (a licença não se adivinha). Sem ficheiro nem `boss.json`, a licença fica por
declarar e a unit entra nos **pontos de atenção** («units de terceiros sem licença reconhecida»). O que se apurou vai
para o CycloneDX (`version`, `licenses`, ligação do projeto) e para o SPDX (`versionInfo`, `licenseDeclared`).

A deteção é uma ajuda e não um parecer jurídico: confirma sempre a licença na fonte da biblioteca.

### O ficheiro `.map` (opcional)

Sem compilar, a lista pode incluir units que não chegam ao executável e não tem as que as bibliotecas usam entre si. Um
**mapa detalhado** resolve isso: compila o projeto uma vez com **Projeto › Opções › Compilador Delphi › Ligação ›
Ficheiro de mapa: Detalhado** (ou `DCC_MapFile=3`). O CodeManager procura-o em `DCC_ExeOutput\<nome>.map` (ou na pasta da
plataforma e da configuração); num **package**, primeiro ao lado do `.bpl` (`DCC_BplOutput\<nome><sufixo>.map`, incluindo
os valores por omissão do IDE, `$(BDSCOMMONDIR)\Bpl` e o sufixo `$(Auto)`). Os mapas de segmentos e de símbolos públicos
(`DCC_MapFile` 1 ou 2) também servem: listam as units ligadas. Um `.map` em que não se acha nenhuma unit (cortado ou de
outro formato) não se usa e aparece um aviso. Com o mapa, o SBOM:

- **confirma** as units realmente ligadas ao executável (a evidência passa a *Mapa de ligação*);
- **acrescenta** as units que ninguém nomeia no código (o que a RTL e as bibliotecas usam entre si);
- assinala as units referenciadas que **ficam fora do mapa** (podem não estar no executável).

### Opções

| Opção | O que faz |
|---|---|
| **Incluir as units do projeto** | lista também o teu próprio código (por omissão não: o SBOM é das dependências) |
| **Confirmar com o ficheiro .map** | usa o mapa, se existir |
| **Calcular os hashes SHA-256** | desliga-se para uma geração mais rápida |
| **Gerar de novo** | volta a gerar (também acontece sozinho quando a análise ou as opções mudam) |

### Exportar

- **CycloneDX (JSON)** — CycloneDX 1.6 (`.cdx.json`).
- **SPDX (JSON)** — SPDX 2.3 (`.spdx.json`).
- **Relatório HTML** — uma página autónoma com o resumo, os pontos de atenção e todos os componentes (tabela ordenável e
  filtro), **nos quatro idiomas** com um seletor na própria página.
- **Markdown** — o mesmo relatório em texto.

Os ficheiros CycloneDX e SPDX levam o **copyright** do projeto (o `LegalCopyright` das informações de versão), quando
existe, e saem sempre pela mesma ordem: dois SBOM do mesmo projeto só diferem no número de série e na data, o que
facilita compará-los.

![Relatório HTML da SBOM](images/22-sbom-relatorio.png)

Os dois ficheiros JSON são **validados** antes de se gravarem (campos obrigatórios, referências, identificadores únicos e
hashes). **Nenhum caminho completo** vai para os ficheiros (só nomes de ficheiros e, nas units do projeto, o caminho
relativo), para não mostrar a estrutura das tuas pastas.

### Limites

- O SBOM é de **units**, não de pacotes: o Delphi não guarda versões nem licenças nas units. A versão e a licença vêm
  dos ficheiros que acompanham a biblioteca (acima); sem eles ficam por declarar (`NOASSERTION` no SPDX) e o fornecedor
  só se indica para a Embarcadero. As units da Embarcadero não têm licença nem versão no relatório.
- Sem `.map` a lista vem das cláusulas `uses` e pode não coincidir exatamente com o executável.
- Para a norma alemã **BSI TR-03183-2** (v2.1.0), que detalha o que o Cyber Resilience Act pede, serve o **CycloneDX 1.6**;
  o SPDX 2.3 fica para as ferramentas que só leem esse formato (a norma pede SPDX 3.0.1 ou mais recente).
- É só leitura: nunca altera o projeto.

A ideia e as regras de classificação adaptam o [DX.Comply](https://github.com/omonien/DX.Comply) (MIT, Olaf Monien).

## Código

Lê o código-fonte de uma unit sem sair da aplicação, em **modo de leitura** (nunca edita nada).

![Leitura do código](images/14-codigo.png)

- **Abrir:** duplo clique numa unit do **Grafo**, ou num ficheiro ou método do **Mapa** e da **Checklist**. Num método,
  a página salta para a linha onde ele começa e destaca-a. Um ficheiro que ainda só existe no plano avisa que não
  existe no código.
- **Separadores:** cada ficheiro aberto fica no seu separador (fecha-se no `×`, com o botão do meio do rato ou com
  **Fechar** / **Fechar todos**). Cada separador lembra o seu scroll e a linha em destaque.
- **Leitura:** números de linha, realce de sintaxe Delphi (palavras reservadas, textos, comentários, números e
  directivas), scroll vertical e horizontal (rato, `Shift` + roda, teclas `↑ ↓ PgUp PgDn Home End`). Um clique numa
  linha destaca-a. **Copiar tudo** põe o ficheiro na área de transferência.
- **SonarQube:** com o Sonar ligado, os problemas e *hotspots* do ficheiro aparecem na margem e numa lista por baixo
  (ver [SonarQube](#sonarqube-opcional)).
- **Fonte e ligaduras:** usa a primeira fonte moderna instalada (a fonte, o tamanho e a cor também se escolhem na página [Aspeto](#aspeto)) (JetBrains Mono, Fira Code, Cascadia Code, Monaspace
  Neon, Source Code Pro ou Consolas); o botão com o nome da fonte passa para a seguinte. **Ligaduras** liga ou desliga
  a fusão dos operadores (`->`, `=>`, `<>`, `:=`, `>=` …). As duas escolhas ficam guardadas nas definições.
- Se o ficheiro mudar no disco, volta a ser lido ao regressares à página. Ao trocar de projeto os separadores
  fecham-se.

## Painel

Uma vista de conjunto, com gráficos que seguem o tema.

![Painel](images/05-painel.png)

- **Cartões de números:** ficheiros concluídos, métodos revistos, Compila e Sonar, cada um com uma mini-curva dos
  últimos registos.
- **Evolução do progresso:** a percentagem de ficheiros concluídos e de métodos revistos ao longo dos dias. A
  aplicação regista **um ponto por dia** de cada vez que as estatísticas mudam; a curva aparece a partir do segundo
  dia.
- **Progresso por camada**, **Estado dos ficheiros** (concluídos, em revisão, a alterar, Compila e Sonar), **Maiores units** (as 10 com mais métodos), **Métodos por
  camada**, **Métodos por ficheiro** (histograma) e **Compila e Sonar por camada**.
- **Métodos mais complexos** (os 10 com maior complexidade ciclomática) e **Complexidade dos métodos** (quantos há
  em cada nível).
- **Métodos com mais parâmetros** e **Métodos mais aninhados** (os 10 de cada, só com valor acima de zero).
- **Métodos de maior complexidade cognitiva** (os 10 com mais) e **Complexidade cognitiva dos métodos** (quantos há em
  cada nível: simples até 15, moderada até 25).
- **Classes mais profundas** (as 10 com maior profundidade de herança) e **Profundidade de herança** (quantas classes em
  cada profundidade).
- Passa o rato pelos gráficos para ver os valores.
- Em janelas estreitas os cartões reorganizam-se em menos colunas.

<details>
<summary>Painel completo (clica para ver)</summary>

![Painel completo](images/06-painel-completo.png)

</details>

## Plano (documento .md)

Se tens (ou vais escrever) um documento Markdown com a estrutura e o código previstos, aponta o projeto para ele em
**Documento do plano**. Com pasta de código **e** plano, o **Mapa** compara-os:

| Etiqueta | Significa |
|---|---|
| `PLANEADO` | Está no plano e ainda não existe no código |
| `EXTRA` | Existe no código mas não está no plano |
| `MOVIDO` | Existe, mas noutra pasta |

Os métodos planeados que ainda não existem aparecem em itálico. As estatísticas passam a incluir a **cobertura do
plano**, que também aparece na **Checklist** (cartão «Plano») e no **Painel** (uma linha de gráficos com a
cobertura por camada e o total de ficheiros e métodos). Sem pasta de código, o documento é analisado sozinho (útil para rever o desenho antes de haver código).

O formato, as regras de correspondência e um exemplo estão em [FORMATO-DO-PLANO.md](FORMATO-DO-PLANO.md).

## Exportar e imprimir

| O quê | Onde | Formatos |
|---|---|---|
| **Estrutura** (pastas → ficheiros → métodos) | Mapa › *Exportar e imprimir estrutura* | Markdown, TXT (árvore), CSV (separador `;`, abre em colunas no Excel) e JSON |
| **Páginas offline** | Projeto ou Mapa/Checklist › *Exportar … (HTML)* | Duas páginas HTML autónomas, com o progresso atual embutido |
| **Checklist** | Checklist › *Markdown* | Copia para a área de transferência |
| **Progresso** | Checklist › *Exportar / Importar* | JSON |
| **Papel / PDF** | Mapa › *Imprimir…* | Diálogo de impressão do Windows. Para PDF, escolhe a impressora «Microsoft Print to PDF». |

Nas exportações da estrutura podes incluir os **métodos** e o **estado e notas** (concluído, Compila, Sonar,
prioridade, nota). O CSV e o JSON levam também as **linhas** e a **complexidade** de cada método. A impressão usa A4 (ou o papel da impressora), letra monoespaçada, quebra de linhas longas com
guias, cabeçalho corrido e rodapé «Página X de N».

## Aspeto

A página **Aspeto** (o pincel, no fim da barra lateral) muda o aspeto da aplicação. As escolhas são **só tuas**: ficam
nas tuas definições (`settings.json`), não nos projetos.

![Página Aspeto](images/17-aspeto.png)

- **Cor de destaque:** a cor dos botões, dos itens selecionados e dos gráficos. Escolhe uma das cores prontas (a
  primeira é a original) ou escreve uma cor livre em `#RRGGBB`. As variantes forte e suave e a cor do texto por cima
  calculam-se sozinhas: no tema claro a cor escurece até o texto branco por cima se ler bem, e no escuro clareia até
  se ler bem sobre os cartões. Aplica-se logo, nos dois temas.
- **Fontes:** a da **interface**, a do **texto técnico** (nomes de ficheiros, números, etiquetas) e a do **código** (a
  página Código). Cada ficha está escrita na própria fonte; só aparecem as instaladas.
- **Tamanho:** a escala do texto da aplicação (90 % a 125 %) e o tamanho do código (9 a 22 pontos, ou «Automático»).
- **Pré-visualização** do código com a fonte, o tamanho e a cor escolhidos, e **Repor aspeto padrão**.

As fontes e a escala repintam logo e, passado um instante sem mexeres, a interface reconstrói-se (como ao mudar de
idioma) para os controlos medirem o texto de novo; o projeto é analisado outra vez. As páginas HTML exportadas e o
papel mantêm o aspeto original.

![Aspeto, no tema escuro, com outra cor](images/18-aspeto-escuro.png)

## Acerca

A última opção da barra lateral, **Acerca** (o «i»), mostra a aplicação por dentro.

![Acerca](images/19-acerca.png)

- **Versão e compilação:** a versão (a do executável), se é uma compilação *Release* ou *Debug*, de 32 ou 64 bits, e
  a data em que foi compilada.
- **Ambiente:** o Delphi que compilou, o Windows, o idioma, se o `git`, o `svn` e o `hg` foram encontrados e a **pasta de
  dados** (`%APPDATA%\CodeManager`).
- **Ligações:** o repositório, as novidades (o registo de alterações), «Reportar um problema» e **Pasta de dados**
  (abre-a no Explorador).
- **Copiar informação** põe na área de transferência um texto de diagnóstico (versão, compilação, sistema, idioma,
  tema, pasta de dados, Git, Subversion e Mercurial) para colares numa *issue*. Não leva nomes de projetos, caminhos de código
  nem credenciais.
- **Licença e créditos:** a licença MIT e o software de terceiros (Chart4D, DUnitX, ícones Material Design, o
  DelphiNodeEditor, que inspirou o Grafo, e o DX.Comply, que inspirou a SBOM); os avisos completos estão em `THIRD-PARTY-NOTICES.md`.

## Tema claro e escuro

O botão da lua/sol, em baixo na barra lateral, alterna o tema (a barra de título do Windows acompanha). Na primeira
execução a aplicação segue o tema do Windows.

| Mapa | Checklist | Painel |
|---|---|---|
| ![Mapa escuro](images/09-mapa-escuro.png) | ![Checklist escura](images/08-checklist-escuro.png) | ![Painel escuro](images/07-painel-escuro.png) |

## Atalhos e pequenos truques

- `/` — põe o foco na pesquisa do Mapa ou da Checklist.
- Dicas ao pairar nos nomes cortados, nas etiquetas do plano e nos projetos da lista.
- O botão **Só prioritários** e as camadas combinam-se com a pesquisa.
- Podes **Reiniciar progresso** (Checklist) para recomeçar uma revisão: apaga marcas, notas e prioridades.

## Onde ficam os dados

Na pasta `%APPDATA%\CodeManager`:

| Ficheiro | Conteúdo |
|---|---|
| `settings.json` | Os projetos, o tema e, se o usas, a configuração do SonarQube (o token vai **cifrado**, só se decifra nesta conta e neste computador) |
| `progress-<id>.json` | O progresso de cada projeto: concluído, estados de revisão, Compila, Sonar, prioridade, notas e o commit Git da revisão |
| `history-<id>.json` | O histórico diário de cada projeto (alimenta a evolução) |
| `*.bak`, `*.corrupt` | A gravação é atómica e guarda a versão anterior em `.bak`. Se um ficheiro ficar danificado, a cópia é restaurada sozinha, o danificado fica em `.corrupt` e a aplicação avisa |

Para fazer uma cópia de segurança, copia essa pasta (sem o token do Sonar, que só funciona na tua conta). Mais pormenores em [ARQUITETURA.md](ARQUITETURA.md#onde-ficam-os-dados).

## Resolução de problemas

| Sintoma | O que verificar |
|---|---|
| «Indique uma pasta de projeto válida» | A pasta não existe ou foi movida. Corrige o campo ou escolhe-a de novo. |
| «Nao foi encontrada nenhuma unidade…» | A pasta não tem `.pas`, `.dpr` ou `.dpk` fora das pastas ignoradas. Confirma as exclusões. |
| Faltam ficheiros no Mapa | Estão numa pasta ignorada (ex.: `bin`, `out`, `modules`). Altera **Pastas a ignorar**. |
| Um método não aparece | O analisador lê declarações de `procedure`, `function`, `constructor` e `destructor` (incluindo de classes e records). Código dentro de comentários ou strings é ignorado. |
| O vigia não reage | Confirma que **Acompanhar alterações** está ligado e que gravaste em disco. Em pastas de rede o Windows pode não avisar. |
| O plano mostra tudo `PLANEADO`/`EXTRA` | Os caminhos do plano não coincidem com os do código. Ver [FORMATO-DO-PLANO.md](FORMATO-DO-PLANO.md#avisos-e-problemas-comuns). |
| A evolução só tem um ponto | O histórico regista um ponto por dia; a curva aparece a partir do segundo dia. |
| Perdi o progresso | Procura em `%APPDATA%\CodeManager` os `progress-<id>.json` (e os `.bak`). Remover um projeto da lista apaga o seu progresso. |
| Não aparece o cartão **Git** | A pasta não está num repositório Git, ou o `git` não está no `PATH`. Abre um terminal e confirma com `git --version` e `git -C <pasta> status`. |
| «ALTERADO» num ficheiro que não mexi | O conteúdo difere do commit da revisão: por exemplo, mudanças de fim de linha, ou um *merge*/*rebase* que o alterou. Volta a rever o ficheiro, ou usa **Voltar a «por rever»**. Se a história foi reescrita e o commit já não existe, o ficheiro deixa de ser avaliado. |
| Não aparece o cartão **SonarQube** | O interruptor está desligado ou o projeto não tem chave (**Projeto › SonarQube**). Nada se liga sem o ativares. |
| Sonar: «O servidor recusou o token» (401) | O token está errado ou o servidor exige um. Gera um *User Token* em *My Account › Security*. |
| Sonar: «O token não tem permissão» (403) | É provavelmente um token de **análise** (só serve para o `sonar-scanner`, não para ler). Usa um *User Token* de uma conta com «Browse» no projeto. |
| Sonar: «Não encontrei o projeto» (404) | A chave não existe nesse servidor. A mensagem lista as chaves que existem; copia a certa (é a `sonar.projectKey`). |
| Sonar: o cartão diz que não há ficheiros analisados | O projeto existe mas ainda não tem análises. Corre o `sonar-scanner` (ver [DESENVOLVIMENTO.md](DESENVOLVIMENTO.md#integração-contínua-e-sonar)). |
| Sonar: «0 ficheiros com problemas» mas há problemas no servidor | A chave pertence a outro projeto, ou os caminhos não coincidem. Os ficheiros associam-se pelo fim do caminho: confirma que a pasta do projeto é a que o Sonar analisou. |
