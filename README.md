# ARA 379 — Teoria dos martingales em Objective-C

![logo](assets/logo.svg)

**O jogo justo, em média.**

![demo](assets/demo.gif)

Um agente de teoria dos martingales escrito em **Objective-C puro**:
runtime GNU (`libobjc`) e libc, sem Foundation nem GNUstep. Como o
`Object` do runtime GNU não tem `+alloc`, o projeto define a sua
própria classe raiz (`Raiz`, via `class_createInstance`) e, a partir
dela, classes de verdade — `Aleatorio`, `Passeio`, `Formulas` — com
mensagens e despacho dinâmico. É Objective-C como ele era antes de
virar sinônimo de iPhone.

Um martingale é o saldo de um jogo justo: sabendo todo o extrato até
hoje, o saldo esperado de amanhã é o saldo de hoje,
E[X<sub>n+1</sub> | passado] = X<sub>n</sub>. Dessa única frase saem a
ruína do jogador, o teorema da parada opcional de Doob, a convergência
quase certa, as cotas de concentração e — trocando a medida de
probabilidade — o preço sem arbitragem de uma opção.

A identidade visual é a do **extrato antigo de caderneta de poupança**:
papel creme pautado, margem vermelha, furos de fichário, lançamentos
em tinta azul (crédito) e vermelha (débito) e o carimbo **SALDO
CONFERIDO** torto no fim da folha.

![print](assets/print.png)

## O que ele calcula

| Pergunta | Resposta do ARA 379 |
|---|---|
| Sair de 10 e tentar chegar a 20 com moeda justa: chance e duração? | 0,5000 de sucesso; 100,0 jogadas em média (= 10 × 10). |
| E com a moeda viciada a favor, p = 0,55? | Sucesso 0,881499, duração média 76,2999 jogadas. |
| E contra, p = 0,45? | Sucesso só 0,118501 — a mesma duração média, por simetria. |
| Uma estratégia de parada muda a média do jogo justo? | Não (Doob): parando em +3, −3 ou 60 passos, E[saldo] = 0,000000 e E[tempo] = 8,9983, por programação dinâmica exata na árvore. |
| Todo submartingale se decompõe? | Sim (Doob): S<sub>n</sub>² = M<sub>n</sub> + n, com M<sub>n</sub> = S<sub>n</sub>² − n martingale (E[M<sub>10</sub>] = 0,000000) e compensador previsível A<sub>n</sub> = n. |
| Quantas vezes o saldo cruza uma faixa? | Cruzamentos ascendentes de (−1, 1) em 10 passos: E = 0,065430, abaixo da cota de Doob 0,426758 — é essa cota que força a convergência quase certa. |
| Martingales multiplicativos? | Wald: (q/p)<sup>S<sub>n</sub></sup> com p = 0,6 tem E[M<sub>8</sub>] = 1,000000. Exponencial: exp(0,5·S<sub>n</sub> − n·log cosh 0,5) tem E[M<sub>10</sub>] = 1,000000. |
| Convergência em L1 é automática? | Não: X<sub>n</sub> = 2<sup>n</sup> se saírem só caras (senão 0) tem E[X<sub>n</sub>] = 1 sempre, mas X<sub>n</sub> → 0 q.c. Já o martingale fechado Y<sub>n</sub> = E[1{S<sub>10</sub> &gt; 0} \| F<sub>n</sub>] fecha: E\|Y<sub>0</sub>−Z\| = 0,4697, E\|Y<sub>5</sub>−Z\| = 0,3104, E\|Y<sub>10</sub>−Z\| = 0. |
| Quão longe o saldo pode ir? | Azuma–Hoeffding: em 100 passos de tamanho 1, P(\|X<sub>100</sub>\| ≥ 20) ≤ 0,270671. |
| Quanto vale uma call? | CRR com S<sub>0</sub> = K = 100, u = 1,1, d = 0,9, r = 0,05, 2 passos: q\* = 0,7500, call = 10,714286, put = 1,417234, delta = 0,750000. O preço descontado é martingale sob q\*. |

![gráfico](assets/grafico.svg)

## Como rodar

Pré-requisitos: gcc com o front-end Objective-C (no Ubuntu 24.04:
`sudo apt install gobjc`) e Python 3 só para o despachante web. Sem
instalar nada no sistema, o lançador também aceita a extração local
dos `.deb` em `~/objc-ara379`:

```sh
apt-get download gobjc-13 gobjc-13-x86-64-linux-gnu libobjc-13-dev
for f in *.deb; do dpkg -x "$f" ~/objc-ara379; done
```

```sh
chmod +x bin/ara379
./bin/ara379 demo        # compila na primeira execução
make test                # autoteste (62 verificações) + CLI + API + SVG
make serve               # página-extrato em http://127.0.0.1:3790/
```

## Comandos

```text
$ ./bin/ara379 --version
ARA 379 1.0.0
```

```text
$ ./bin/ara379 demo
ARA 379 — Teoria dos martingales em Objective-C
O jogo justo, em média.

[1] O saldo de um jogo justo é um martingale:
    E[X_{n+1} | passado] = X_n. Cem lançamentos (semente 379):
    saldo final -16, máximo 0, mínimo -16

[2] Ruína do jogador: sair de 10 e tentar chegar a 20
    moeda justa (p = 0,5): sucesso 0,5000, duração média 100,0 jogadas
    moeda viciada a favor (p = 0,55): sucesso 0,881499
    moeda viciada contra (p = 0,45): sucesso 0,118501

[3] Parada opcional de Doob (parar em +3, -3 ou 60 passos,
    enumeração exata da árvore): E[saldo ao parar] = 0,000000,
    E[tempo] = 8,9983, P(bater no topo) = 0,4999
    nenhuma estratégia de parada muda a média do jogo justo

[4] Decomposição de Doob: S_n^2 = M_n + n, com M martingale
    (E[S_10^2 - 10] = 0,000000) e compensador previsível A_n = n
    cruzamentos ascendentes de (-1, 1) em 10 passos:
    E[cruzamentos] = 0,065430 <= cota de Doob 0,426758

[5] Martingale de Wald (p = 0,6): M_n = (q/p)^{S_n} tem
    E[M_8] = 1,000000; o exponencial exp(0,5 S_n - n log cosh 0,5)
    tem E[M_10] = 1,000000 no jogo justo

[6] Convergência L1: X_n = 2^n se saírem só caras, senão 0,
    tem E[X_n] = 1,0000 para todo n, mas X_n -> 0 quase certamente:
    sem integrabilidade uniforme, a média não acompanha.
    Já o martingale fechado Y_n = E[1{S_10>0}|F_n] fecha em L1:
    E|Y_0-Z| = 0,4697, E|Y_5-Z| = 0,3104, E|Y_10-Z| = 0,0000

[7] Azuma-Hoeffding: em 100 passos de tamanho 1,
    P(|X_100| >= 20) <= 0,270671 (a cauda exata é bem menor)

[8] Precificação neutra ao risco (CRR): S0 = 100, K = 100,
    u = 1,1, d = 0,9, r = 0,05, 2 passos: q* = 0,7500,
    call = 10,714286, delta = 0,750000 — o preço descontado é martingale
    sob q*, e é isso que fixa o preço sem arbitragem.
```

(Sim, a semente 379 perde 16 em 100 lançamentos justos e nunca fica
positiva. É o ponto: martingale não promete trajetória boa, promete
média honesta.)

```text
$ ./bin/ara379 ruina 5 10 0.6
ruína do jogador: início 5, meta 10, p = 0,6000
P(chegar à meta) = 0,883636
P(ruína)         = 0,116364
duração média    = 19,1818 jogadas
```

```text
$ ./bin/ara379 passeio 379 5
extrato do jogo (semente 379, p = 0,5000)
   1  debito  -1  saldo -1
   2  credito +1  saldo 0
   3  debito  -1  saldo -1
   4  debito  -1  saldo -2
   5  credito +1  saldo -1
saldo final -1, máximo 0, mínimo -2
```

Outros comandos: `parada`, `doob`, `wald`, `azuma [n t]`,
`opcao [S0 K u d r n]`, `grafico` e `logo` (SVG no stdout), `pagina`
(HTML no stdout), `api <nome> [valor]`, `autoteste`, `ajuda`.

## Web e API

`make serve` sobe um despachante Python (só stdlib) em
`127.0.0.1:3790` — só localhost. A página é a folha da caderneta com
os lançamentos; a matemática toda vem do núcleo Objective-C.

| Rota | Resposta |
|---|---|
| `GET /` | página-extrato (HTML do núcleo) |
| `GET /api/resumo` | projeto, tema, linguagem, slogan |
| `GET /api/ruina?valor=0.55` | sucesso e duração para p dado (início 10, meta 20) |
| `GET /api/parada` | parada opcional exata (±3, teto 60) |
| `GET /api/doob` | cruzamentos, cota de Doob, E[M<sub>10</sub>] |
| `GET /api/wald` | esperanças de Wald e do exponencial |
| `GET /api/azuma?valor=100` | cota de Azuma–Hoeffding |
| `GET /api/opcao?valor=2` | q\*, call, put e delta (CRR) |
| `GET /api/passeio?valor=379` | saldo final, máximo e mínimo da semente |

Parâmetro inválido → 400; rota desconhecida → 404; método ≠ GET → 405.

```text
$ curl -s http://127.0.0.1:3790/api/parada
{"barreira":3,"passos_max":60,"esperanca_saldo":0.000000,"esperanca_tempo":8.9983,"prob_topo":0.4999}
```

## Testes

```sh
make test
```

Roda o autoteste interno em Objective-C (**62/62 verificações**:
fórmulas da ruína conferidas contra os valores fechados, parada
opcional e cruzamentos por programação dinâmica exata, esperanças dos
martingales de Wald/exponencial/Doob iguais a 1 ou 0, paridade
put–call, replicação pelo delta, RNG determinístico) e a suíte de
shell (CLI, API, códigos de erro e `grafico.svg`/`logo.svg` byte a
byte contra os arquivos em `assets/`).

## Estrutura

```text
bin/ara379            lançador (compila na primeira execução)
src/Martingales.h     interface das classes (Raiz, Aleatorio, Passeio, Formulas)
src/Martingales.m     núcleo matemático em Objective-C
src/main.m            CLI, demo, SVG, página-extrato, API, autoteste
src/servidor.py       despachante HTTP mínimo (só stdlib, 127.0.0.1:3790)
tests/testes.sh       suíte de shell
tools/make_gifs.py    gera demo.gif e print.png (Pillow)
assets/               logo.svg, grafico.svg, demo.gif, print.png
```

Linguagem principal: Objective-C.

## Ressalvas

- Objective-C **sem Foundation**: nada de `NSString`/`NSArray`; strings
  são C, arrays são `malloc`, e a classe raiz é do projeto. Quem
  espera GNUstep/Cocoa não vai encontrar — é proposital, para o núcleo
  depender só do runtime GNU e da libc.
- O gerador pseudoaleatório é um xorshift64\* próprio, determinístico
  por semente: ótimo para reproduzir o extrato, péssimo para apostar
  dinheiro de verdade.
- A parada opcional e os cruzamentos são exatos por programação
  dinâmica sobre os estados da árvore binomial; o teto de 60 passos é
  a hipótese do teorema de Doob, não um atalho numérico — sem teto,
  "esperar o +1" termina em 1 q.c. com E[tempo] infinito.
- A precificação é o modelo binomial de Cox–Ross–Rubinstein com
  parâmetros de brinquedo; não é recomendação de investimento.
- A cota de Azuma–Hoeffding é uma cota, não a cauda exata: 0,270671
  contra uma probabilidade real bem menor.

## Licença

MIT — ver [LICENSE](LICENSE).
