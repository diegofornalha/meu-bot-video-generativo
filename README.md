# meu-bot-video-generativo

O **Vídeo generativo** do [meu-bot](https://github.com/diegofornalha/meu-bot): um vídeo a partir de uma frase, gerado
por código em doze motores: Three.js + 3DGS (cena 3D de gaussian splats), ASCII (a cena redesenhada em caracteres),
pixel art (skill pixelcore), Combinado (a mesma cena passando por splats, ASCII e pixels), Sprite stacking (objetos em
pixel art que giram em falso 3D), Corte 3D (uma coisa aberta ao meio, camada por camada), Fachada que se abre (um prédio ou navio, andar por andar), Mecanismo desmontado (uma máquina, peça por peça), Cidade de blocos (um desenho 3D com bonecos de blocos) e três que contam histórias com mapa: Mapa animado, Linha do tempo e Mapa em quadrinhos. O agente escreve a cena olhando fotos dela, o Estúdio confere, renderiza e entrega o
MP4.

Módulo `video-generativo`, página **Estúdio generativo** em `127.0.0.1:8869`. Antes morava em `generativo/` do
[meu-bot-video](https://github.com/diegofornalha/meu-bot-video); o histórico veio junto. A
[Folha de quadros](https://github.com/diegofornalha/meu-bot-video-folhas) usa a cena e as fotos daqui.

## Instalar colando o link

1. No meu-bot, abra **Módulos › Meus módulos › Importar pelo link**.
2. Cole `https://github.com/diegofornalha/meu-bot-video-generativo`.
3. Confira a prévia (nome, descrição, requisitos, porta 8869, versão e commit) e clique em **Instalar**.
4. Abra o **Estúdio generativo**, escreva o que o vídeo deve mostrar, escolha o motor e clique em Criar o vídeo.

**Atualizar** baixa de novo e mostra o commit novo antes de trocar. **Remover** para a página e apaga a cópia. As cenas
e os vídeos ficam em `~/.local/share/meu-bot-video/generativo`, a mesma pasta de quando o módulo vinha no
meu-bot-video, então nada se perde ao trocar de um para o outro.

Requisitos: Google Chrome (o render usa o Chrome sem janela), Claude Code, Node 22 ou mais novo e ffmpeg. Na primeira vez
o instalador baixa three 0.187, Spark 2.4 e as skills pixelcore e sprite-stacking (MIT, ~30 MB, versão fixa). Só o
motor Sprite stacking precisa de Python 3.9 ou mais novo (o primeiro vídeo cria um ambiente com Pillow e NumPy, ~60 MB).

## Rodar pelo terminal

```sh
git clone https://github.com/diegofornalha/meu-bot-video-generativo
cd meu-bot-video-generativo
sh modulo-generativo/instalar.sh          # sobe o Estúdio em http://127.0.0.1:8869
sh modulo-generativo/testar.sh            # termina em teste=ok
sh modulo-generativo/desinstalar.sh       # para a página; nunca apaga dados
```

Sem `MODULO_PAGINA_TOKEN` a página abre sem token (só em `127.0.0.1`). Para testar sem tocar no Estúdio de verdade nem
nos seus projetos, use outra porta, outra pasta de dados e pule os downloads:

```sh
D=$(mktemp -d); echo tokenDeTeste > "$D/pagina.token"
export MODULO_DIR="$D" MODULO_PAGINA_TOKEN="$D/pagina.token" MODULO_OPCOES="$D/opcoes.json" MODULO_DADOS="$D/dados" PORTA_DE_TESTE=8893 GENERATIVO_SEM_BAIXAR=1
sh modulo-generativo/instalar.sh
open "http://127.0.0.1:8893/?token=tokenDeTeste"
sh modulo-generativo/testar.sh
sh modulo-generativo/desinstalar.sh
```

| Variável | Padrão | Para quê |
|---|---|---|
| `MODULO_DADOS` ou `MEU_BOT_VIDEO_DADOS` | `~/.local/share/meu-bot-video` | onde ficam cenas, vídeos e as bibliotecas baixadas (em `generativo/`) |
| `MEU_BOT_VIDEO_ENTREGAS` | `entregas` do `config.json` | para onde vai o MP4 pronto (em `generativo/`) |
| `MODULO_PAGINA_TOKEN` | nenhum | arquivo com o token que a página exige |
| `MODULO_OPCOES` | `~/.local/share/meu-bot/modulos/video-generativo/opcoes.json` | as opções salvas no app |
| `PORTA_DE_TESTE` | `8869` | outra porta, para testar ao lado do Estúdio de verdade |
| `GENERATIVO_SEM_BAIXAR` | vazio | `1` não baixa as bibliotecas ao ligar (o Estúdio baixa no primeiro vídeo do motor) |
| `CHROME` | o Google Chrome do sistema | outro Chrome ou Chromium para o render |

## O que tem aqui

```
modulos.json              a ficha do módulo (um só), a que o meu-bot lê na prévia
config.json               a pasta de entregas
docs/produto.md           o que o agente pode dizer sobre o meu-bot (tirado de agentesgrok.com)
modulo-generativo/        instalar.sh, desinstalar.sh e testar.sh (o contrato do meu-bot)
generativo/               o Estúdio: server.mjs, motores, render pelo Chrome, fontes.mjs (downloads), base/, exemplos/ e ui/
  CONTRATO.md             o que a cena.js tem de exportar (3dgs, ascii, misto)
  CONTRATO-PILHA.md       o contrato do motor Sprite stacking
  CONTRATO-CORTE.md       o contrato do motor Corte 3D (guia adaptado do Astra Animation Playbook, MIT)
  CONTRATO-ABRE.md        o contrato do motor Fachada que se abre (guia adaptado do kit de zeshflow, MIT)
  CONTRATO-MECANISMO.md   o contrato do motor Mecanismo desmontado (guia adaptado de Marina, MIT)
  CONTRATO-BLOCOS.md      o contrato do motor Cidade de blocos
  CONTRATO-MAPA.md        o contrato do motor Mapa animado (uma história num mapa de satélite)
  CONTRATO-LINHA.md       o contrato do motor Linha do tempo
  CONTRATO-ILHA.md        o contrato do motor Mapa em quadrinhos
ferramentas/checar.sh     a prova: sintaxe, JSONs, versão e testes; termina em "erros: 0"
tests/                    o contrato com o meu-bot e uma instalação de verdade numa porta livre
CHANGELOG.md              o que mudou em cada versão
```

## Versões

`x.y.z` em três lugares sempre iguais: `versao` no `modulos.json`, a seção de cima do `CHANGELOG.md` e a marca
`video-generativo-v<versão>` no git (criada sozinha ao mesclar). O que está na `main` é o que o app baixa.

## PR entra sozinha

Como no meu-bot: PR de quem é do repositório entra na `main` sem ninguém apertar botão.

- **Testes** (`testes.yml`) roda o `ferramentas/checar.sh` em toda PR, inclusive de fork, só com leitura e sem segredo.
- **Revisão Claude** (`revisao-pr.yml`) comenta a PR quando ela abre (precisa do segredo `CLAUDE_CODE_OAUTH_TOKEN`).
- **Entrar** (`entrar.yml` + `ferramentas/entrar.mjs`) junta a PR com a `main`, roda a checagem e, passando, mescla e
  cria a marca da versão.
- **Segura a PR:** rascunho, rótulo `nao-mesclar`, "NÃO MESCLAR" no título, conversa da revisão sem resolver, conflito
  ou checagem falhando. PR de fork e PR que mexe em `.github/workflows` entram à mão.

## Licença e terceiros

Código do módulo: [MIT](LICENSE). De terceiros, o repositório só traz os dados do mapa
(`generativo/base/mapa/`: Blue Marble, da NASA, e Natural Earth, os dois em domínio público)
e a letra Caveat (`generativo/base/fontes/`, SIL OFL 1.1). O `generativo/fontes.mjs` baixa, em versão
fixa e com a licença junto, [three.js](https://github.com/mrdoob/three.js) 0.187 (MIT, sha256 conferido),
[Spark](https://github.com/sparkjsdev/spark) 2.4 (MIT, sha256 conferido), a skill
[pixelcore](https://github.com/xikhar/pixelcore) (MIT, © 2026 Shikhar) e a skill
[sprite-stacking](https://github.com/danielwh2/sprite-stacking) (MIT, © 2026 Daniel White), estas duas num commit
fixo. O `generativo/base/pilha.js` segue a técnica e os números da sprite-stacking, com o crédito no arquivo.

Como contribuir: [CONTRIBUTING.md](CONTRIBUTING.md).
