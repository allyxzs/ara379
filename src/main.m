/* ARA 379 — Teoria dos martingales em Objective-C.
 * "O jogo justo, em média."
 * CLI: demo, passeio, ruina, parada, doob, wald, azuma, opcao,
 * grafico, logo, pagina, api, autoteste, ajuda, --version. */
#import "Martingales.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* anel de buffers: vários br() no mesmo printf não se sobrescrevem */
static char aneis[12][64];
static int anelAtual = 0;
static const char *br(double v, int casas) {
    char *destino = aneis[anelAtual];
    anelAtual = (anelAtual + 1) % 12;
    formataBR(destino, 64, v, casas);
    return destino;
}
static const char *br2(double v, int casas) { return br(v, casas); }

static int uso(void) {
    printf("ARA 379 — Teoria dos martingales em Objective-C\n"
           "O jogo justo, em média.\n\n"
           "Uso: ara379 <comando> [argumentos]\n"
           "  demo                     passeio pelo extrato inteiro\n"
           "  passeio [semente passos p]  trajetória do saldo\n"
           "  ruina [i N p]            ruína do jogador: sucesso e duração\n"
           "  parada                   parada opcional exata na árvore\n"
           "  doob                     decomposição e cruzamentos de Doob\n"
           "  wald                     martingales de Wald e exponencial\n"
           "  azuma [n t]              cota de Azuma-Hoeffding\n"
           "  opcao [S0 K u d r n]     call binomial (CRR) e delta\n"
           "  grafico                  SVG das trajetórias (stdout)\n"
           "  logo                     SVG do logo (stdout)\n"
           "  pagina                   página-extrato HTML (stdout)\n"
           "  api <nome> [param]       JSON: resumo ruina parada doob\n"
           "                           wald azuma opcao passeio\n"
           "  autoteste                verificações internas\n"
           "  --version                ARA 379 1.0.0\n");
    return 0;
}

static int demo(void) {
    double eSaldo, eTempo, pTopo;
    [Formulas paradaOpcionalBarreira:3 passos:60 probabilidade:0.5
                    esperancaSaldo:&eSaldo esperancaTempo:&eTempo
                   probBaterTopo:&pTopo];
    double cruz = [Formulas esperancaCruzamentosDe:-1 ate:1 passos:10
                                     probabilidade:0.5];
    double cotaCruz = [Formulas esperancaParteNegativaAbaixoDe:-1 passos:10
                                                 probabilidade:0.5] / 2.0;
    Passeio *caminho = [Passeio simulaComSemente:379 passos:100
                                   probabilidade:0.5 saldoInicial:0];
    printf("ARA 379 — Teoria dos martingales em Objective-C\n"
           "O jogo justo, em média.\n\n"
           "[1] O saldo de um jogo justo é um martingale:\n"
           "    E[X_{n+1} | passado] = X_n. Cem lançamentos (semente 379):\n"
           "    saldo final %s, máximo %s, mínimo %s\n\n",
           br([caminho saldoFinal], 0), br2([caminho maximo], 0),
           br([caminho minimo], 0));
    printf("[2] Ruína do jogador: sair de 10 e tentar chegar a 20\n"
           "    moeda justa (p = 0,5): sucesso %s, duração média %s jogadas\n"
           "    moeda viciada a favor (p = 0,55): sucesso %s\n"
           "    moeda viciada contra (p = 0,45): sucesso %s\n\n",
           br([Formulas probabilidadeDeSucessoInicio:10 meta:20
                                       probabilidade:0.5], 4),
           br2([Formulas duracaoEsperadaInicio:10 meta:20
                                 probabilidade:0.5], 1),
           br([Formulas probabilidadeDeSucessoInicio:10 meta:20
                                       probabilidade:0.55], 6),
           br2([Formulas probabilidadeDeSucessoInicio:10 meta:20
                                        probabilidade:0.45], 6));
    printf("[3] Parada opcional de Doob (parar em +3, -3 ou 60 passos,\n"
           "    enumeração exata da árvore): E[saldo ao parar] = %s,\n"
           "    E[tempo] = %s, P(bater no topo) = %s\n"
           "    nenhuma estratégia de parada muda a média do jogo justo\n\n",
           br(eSaldo, 6), br2(eTempo, 4), br(pTopo, 4));
    printf("[4] Decomposição de Doob: S_n^2 = M_n + n, com M martingale\n"
           "    (E[S_10^2 - 10] = %s) e compensador previsível A_n = n\n"
           "    cruzamentos ascendentes de (-1, 1) em 10 passos:\n"
           "    E[cruzamentos] = %s <= cota de Doob %s\n\n",
           br([Formulas esperancaFuncao:1 passos:10 probabilidade:0.5], 6),
           br(cruz, 6), br2(cotaCruz, 6));
    printf("[5] Martingale de Wald (p = 0,6): M_n = (q/p)^{S_n} tem\n"
           "    E[M_8] = %s; o exponencial exp(0,5 S_n - n log cosh 0,5)\n"
           "    tem E[M_10] = %s no jogo justo\n\n",
           br([Formulas esperancaFuncao:2 passos:8 probabilidade:0.6], 6),
           br2([Formulas esperancaFuncao:3 passos:10 probabilidade:0.5], 6));
    printf("[6] Convergência L1: X_n = 2^n se saírem só caras, senão 0,\n"
           "    tem E[X_n] = %s para todo n, mas X_n -> 0 quase certamente:\n"
           "    sem integrabilidade uniforme, a média não acompanha.\n"
           "    Já o martingale fechado Y_n = E[1{S_10>0}|F_n] fecha em L1:\n"
           "    E|Y_0-Z| = %s, E|Y_5-Z| = %s, E|Y_10-Z| = %s\n\n",
           br([Formulas esperancaFuncao:4 passos:10 probabilidade:0.5], 4),
           br([Formulas distanciaL1FechadoPasso:0 horizonte:10], 4),
           br2([Formulas distanciaL1FechadoPasso:5 horizonte:10], 4),
           br([Formulas distanciaL1FechadoPasso:10 horizonte:10], 4));
    printf("[7] Azuma-Hoeffding: em 100 passos de tamanho 1,\n"
           "    P(|X_100| >= 20) <= %s (a cauda exata é bem menor)\n\n",
           br([Formulas limiteAzumaPassos:100 desvio:20], 6));
    printf("[8] Precificação neutra ao risco (CRR): S0 = 100, K = 100,\n"
           "    u = 1,1, d = 0,9, r = 0,05, 2 passos: q* = %s,\n"
           "    call = %s, delta = %s — o preço descontado é martingale\n"
           "    sob q*, e é isso que fixa o preço sem arbitragem.\n",
           br([Formulas qEstrelaSobe:1.1 desce:0.9 taxa:0.05], 4),
           br2([Formulas precoOpcaoSpot:100 strike:100 sobe:1.1 desce:0.9
                                   taxa:0.05 passos:2 ehCall:YES], 6),
           br([Formulas deltaOpcaoSpot:100 strike:100 sobe:1.1 desce:0.9
                                  taxa:0.05 passos:2 ehCall:YES], 6));
    [caminho libera];
    return 0;
}

static int cmdPasseio(int argc, char **argv) {
    unsigned long long semente = argc > 2 ? strtoull(argv[2], NULL, 10) : 379;
    int passos = argc > 3 ? atoi(argv[3]) : 20;
    double p = argc > 4 ? strtod(argv[4], NULL) : 0.5;
    if (passos < 1 || passos > 100000 || p <= 0 || p >= 1) {
        fprintf(stderr, "erro: passos em 1..100000 e p em (0,1)\n");
        return 2;
    }
    Passeio *c = [Passeio simulaComSemente:semente passos:passos
                             probabilidade:p saldoInicial:0];
    printf("extrato do jogo (semente %llu, p = %s)\n", semente, br(p, 4));
    for (int i = 1; i <= passos; i++) {
        double delta = [c saldoNoPasso:i] - [c saldoNoPasso:i - 1];
        printf("%4d  %s  saldo %s\n", i, delta > 0 ? "credito +1" : "debito  -1",
               br([c saldoNoPasso:i], 0));
    }
    printf("saldo final %s, máximo %s, mínimo %s\n",
           br([c saldoFinal], 0), br2([c maximo], 0), br([c minimo], 0));
    [c libera];
    return 0;
}

static int cmdRuina(int argc, char **argv) {
    int i = argc > 2 ? atoi(argv[2]) : 10;
    int N = argc > 3 ? atoi(argv[3]) : 20;
    double p = argc > 4 ? strtod(argv[4], NULL) : 0.55;
    if (i <= 0 || N <= i || p <= 0 || p >= 1) {
        fprintf(stderr, "erro: 0 < i < N e p em (0,1)\n");
        return 2;
    }
    printf("ruína do jogador: início %d, meta %d, p = %s\n", i, N, br(p, 4));
    printf("P(chegar à meta) = %s\n",
           br([Formulas probabilidadeDeSucessoInicio:i meta:N
                                       probabilidade:p], 6));
    printf("P(ruína)         = %s\n",
           br(1.0 - [Formulas probabilidadeDeSucessoInicio:i meta:N
                                              probabilidade:p], 6));
    printf("duração média    = %s jogadas\n",
           br([Formulas duracaoEsperadaInicio:i meta:N probabilidade:p], 4));
    return 0;
}

static int cmdParada(void) {
    double eSaldo, eTempo, pTopo;
    [Formulas paradaOpcionalBarreira:3 passos:60 probabilidade:0.5
                    esperancaSaldo:&eSaldo esperancaTempo:&eTempo
                   probBaterTopo:&pTopo];
    printf("parada opcional: parar em +3, -3 ou após 60 passos (jogo justo)\n");
    printf("E[saldo ao parar] = %s\n", br(eSaldo, 6));
    printf("E[tempo de parada] = %s\n", br(eTempo, 4));
    printf("P(bater em +3) = %s\n", br(pTopo, 4));
    printf("o teorema de Doob: com tempo limitado, parar não muda a média.\n"
           "Sem o limite (esperar o +1 custe o que custar), o saldo final\n"
           "é 1 com probabilidade 1, mas E[tempo] = infinito: a hipótese\n"
           "que falta é exatamente a que o teorema exige.\n");
    return 0;
}

static int cmdDoob(void) {
    double cruz = [Formulas esperancaCruzamentosDe:-1 ate:1 passos:10
                                     probabilidade:0.5];
    double cota = [Formulas esperancaParteNegativaAbaixoDe:-1 passos:10
                                             probabilidade:0.5] / 2.0;
    printf("decomposição de Doob de S_n^2 (submartingale):\n"
           "  S_n^2 = M_n + A_n,  M_n = S_n^2 - n (martingale),\n"
           "  A_n = n (crescente e previsível: conhecido antes do passo)\n"
           "  E[M_10] = %s\n\n",
           br([Formulas esperancaFuncao:1 passos:10 probabilidade:0.5], 6));
    printf("lema dos cruzamentos ascendentes, faixa (-1, 1), 10 passos:\n"
           "  E[cruzamentos] = %s\n"
           "  cota de Doob E[(-1 - X_10)+] / 2 = %s\n"
           "  é essa cota que força a convergência quase certa.\n",
           br(cruz, 6), br2(cota, 6));
    return 0;
}

static int cmdWald(void) {
    printf("martingale de Wald (p = 0,6, q = 0,4): M_n = (q/p)^{S_n}\n"
           "  cada passo multiplica por q/p (sobe) ou p/q (desce):\n"
           "  fator médio = p*(q/p) + q*(p/q) = 1, logo E[M_8] = %s\n\n",
           br([Formulas esperancaFuncao:2 passos:8 probabilidade:0.6], 6));
    printf("martingale exponencial (jogo justo, teta = 0,5):\n"
           "  M_n = exp(teta S_n - n log cosh teta), E[M_10] = %s\n"
           "  é a mudança de medida de Girsanov em versão discreta:\n"
           "  sob a nova medida o passeio ganha deriva tanh(teta) = %s.\n",
           br([Formulas esperancaFuncao:3 passos:10 probabilidade:0.5], 6),
           br2(tanh(0.5), 6));
    return 0;
}

static int cmdAzuma(int argc, char **argv) {
    int n = argc > 2 ? atoi(argv[2]) : 100;
    double t = argc > 3 ? strtod(argv[3], NULL) : 20;
    if (n < 1 || t < 0) {
        fprintf(stderr, "erro: n >= 1 e t >= 0\n");
        return 2;
    }
    printf("Azuma-Hoeffding: diferenças limitadas por 1, %d passos\n"
           "P(|X_%d - X_0| >= %s) <= 2 exp(-t^2/(2n)) = %s\n",
           n, n, br(t, 2), br2([Formulas limiteAzumaPassos:n desvio:t], 6));
    return 0;
}

static int cmdOpcao(int argc, char **argv) {
    double s0 = argc > 2 ? strtod(argv[2], NULL) : 100;
    double k = argc > 3 ? strtod(argv[3], NULL) : 100;
    double u = argc > 4 ? strtod(argv[4], NULL) : 1.1;
    double d = argc > 5 ? strtod(argv[5], NULL) : 0.9;
    double r = argc > 6 ? strtod(argv[6], NULL) : 0.05;
    int n = argc > 7 ? atoi(argv[7]) : 2;
    if (s0 <= 0 || k <= 0 || u <= d || d <= 0 || n < 1 || n > 1000 ||
        [Formulas qEstrelaSobe:u desce:d taxa:r] <= 0 ||
        [Formulas qEstrelaSobe:u desce:d taxa:r] >= 1) {
        fprintf(stderr, "erro: parâmetros fora da faixa sem arbitragem\n");
        return 2;
    }
    printf("call europeia binomial (CRR): S0 = %s, K = %s, u = %s, "
           "d = %s, r = %s, %d passos\n",
           br(s0, 2), br2(k, 2), br(u, 4), br2(d, 4), br(r, 4), n);
    printf("q* (neutra ao risco) = %s\n",
           br([Formulas qEstrelaSobe:u desce:d taxa:r], 6));
    printf("preço da call = %s\n",
           br([Formulas precoOpcaoSpot:s0 strike:k sobe:u desce:d taxa:r
                                 passos:n ehCall:YES], 6));
    printf("preço da put  = %s\n",
           br([Formulas precoOpcaoSpot:s0 strike:k sobe:u desce:d taxa:r
                                 passos:n ehCall:NO], 6));
    printf("delta da call = %s\n",
           br([Formulas deltaOpcaoSpot:s0 strike:k sobe:u desce:d taxa:r
                                 passos:n ehCall:YES], 6));
    return 0;
}

/* ---------- gráfico e logo (SVG, papel de caderneta) ---------- */
static int grafico(void) {
    const int L = 820, A = 460;
    printf("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"%d\" "
           "height=\"%d\" viewBox=\"0 0 %d %d\">\n", L, A, L, A);
    printf("<rect width=\"%d\" height=\"%d\" fill=\"#f7f1dc\"/>\n", L, A);
    for (int y = 60; y < A - 40; y += 28)
        printf("<line x1=\"0\" y1=\"%d\" x2=\"%d\" y2=\"%d\" "
               "stroke=\"#b9c8d8\" stroke-width=\"1\"/>\n", y, L, y);
    printf("<line x1=\"64\" y1=\"0\" x2=\"64\" y2=\"%d\" "
           "stroke=\"#c96a5e\" stroke-width=\"1.5\"/>\n", A);
    printf("<text x=\"84\" y=\"38\" font-family=\"monospace\" font-size=\"19\" "
           "fill=\"#2e4a62\">ARA 379 — saldos de jogos justos "
           "(martingales)</text>\n");
    printf("<text x=\"84\" y=\"58\" font-family=\"monospace\" font-size=\"12\" "
           "fill=\"#6b7c8c\">100 lançamentos por extrato; a média de "
           "amanhã é o saldo de hoje</text>\n");
    /* eixo do zero e barreiras +-15 */
    double escala = 9.0;
    int yZero = 250;
    for (int b = -15; b <= 15; b += 15) {
        int y = yZero - (int)(b * escala);
        printf("<line x1=\"70\" y1=\"%d\" x2=\"%d\" y2=\"%d\" stroke=\"%s\" "
               "stroke-width=\"%s\" stroke-dasharray=\"%s\"/>\n",
               y, L - 30, y, b == 0 ? "#2e4a62" : "#c96a5e",
               b == 0 ? "1.5" : "1", b == 0 ? "none" : "5 4");
        printf("<text x=\"34\" y=\"%d\" font-family=\"monospace\" "
               "font-size=\"12\" fill=\"#2e4a62\">%+d</text>\n", y + 4, b);
    }
    const char *cores[] = {"#20507e", "#8c3b2e", "#3d6b35", "#6b4a8c",
                           "#9a6a1c", "#2e6b6b"};
    for (int s = 0; s < 6; s++) {
        Passeio *c = [Passeio simulaComSemente:(unsigned long long)(379 + s * 17)
                                       passos:100 probabilidade:0.5
                                 saldoInicial:0];
        printf("<polyline fill=\"none\" stroke=\"%s\" stroke-width=\"1.6\" "
               "points=\"", cores[s]);
        for (int i = 0; i <= 100; i++) {
            double x = 70 + i * 7.2;
            double y = yZero - [c saldoNoPasso:i] * escala;
            if (y < 66) y = 66;
            if (y > A - 46) y = A - 46;
            printf("%.1f,%.1f ", x, y);
        }
        printf("\"/>\n");
        [c libera];
    }
    printf("<text x=\"84\" y=\"%d\" font-family=\"monospace\" font-size=\"12\" "
           "fill=\"#6b7c8c\">linhas tracejadas vermelhas: barreiras de "
           "parada em +15 e -15</text>\n", A - 18);
    printf("</svg>\n");
    return 0;
}

static int logo(void) {
    printf("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"640\" "
           "height=\"180\" viewBox=\"0 0 640 180\">\n"
           "<rect width=\"640\" height=\"180\" fill=\"#f7f1dc\"/>\n");
    for (int y = 44; y < 180; y += 28)
        printf("<line x1=\"0\" y1=\"%d\" x2=\"640\" y2=\"%d\" "
               "stroke=\"#b9c8d8\" stroke-width=\"1\"/>\n", y, y);
    printf("<line x1=\"52\" y1=\"0\" x2=\"52\" y2=\"180\" stroke=\"#c96a5e\" "
           "stroke-width=\"1.5\"/>\n"
           "<text x=\"72\" y=\"66\" font-family=\"monospace\" font-size=\"34\" "
           "font-weight=\"bold\" fill=\"#2e4a62\">ARA 379</text>\n"
           "<text x=\"72\" y=\"98\" font-family=\"monospace\" font-size=\"16\" "
           "fill=\"#20507e\">teoria dos martingales em Objective-C</text>\n"
           "<text x=\"72\" y=\"126\" font-family=\"monospace\" font-size=\"15\" "
           "font-style=\"italic\" fill=\"#8c3b2e\">o jogo justo, em "
           "média</text>\n");
    /* mini extrato: degraus do saldo */
    int x = 430, y = 120;
    const int passos[] = {1, 1, -1, 1, -1, -1, 1, 1, 1, -1, 1, -1};
    printf("<polyline fill=\"none\" stroke=\"#20507e\" stroke-width=\"2.5\" "
           "points=\"%d,%d ", x, y);
    for (int i = 0; i < 12; i++) {
        x += 14;
        printf("%d,%d ", x, y);
        y -= passos[i] * 12;
        printf("%d,%d ", x, y);
    }
    printf("\"/>\n"
           "<line x1=\"424\" y1=\"120\" x2=\"610\" y2=\"120\" "
           "stroke=\"#c96a5e\" stroke-width=\"1\" stroke-dasharray=\"4 3\"/>\n"
           "</svg>\n");
    return 0;
}

/* ---------- página-extrato ---------- */
static int pagina(void) {
    Passeio *c = [Passeio simulaComSemente:379 passos:14
                             probabilidade:0.5 saldoInicial:10];
    printf("<!DOCTYPE html>\n<html lang=\"pt-BR\"><head><meta charset=\"utf-8\">"
           "<title>ARA 379 — caderneta do jogo justo</title><style>"
           "body{background:#e8e0c8;font-family:'Courier New',monospace;"
           "color:#2e4a62;margin:0;padding:28px}"
           ".folha{max-width:760px;margin:0 auto;background:#f7f1dc;"
           "background-image:repeating-linear-gradient(#f7f1dc 0 27px,"
           "#b9c8d8 27px 28px);border:1px solid #c9bc96;"
           "box-shadow:2px 3px 0 #c9bc96;padding:26px 34px 30px 74px;"
           "position:relative}"
           ".folha:before{content:'';position:absolute;left:56px;top:0;"
           "bottom:0;border-left:2px solid #c96a5e}"
           "h1{font-size:26px;margin:0 0 2px;letter-spacing:2px}"
           ".slogan{font-style:italic;color:#8c3b2e;margin:0 0 14px}"
           "table{border-collapse:collapse;width:100%%;font-size:14px;"
           "line-height:28px}"
           "th{text-align:left;border-bottom:2px solid #2e4a62;"
           "border-top:2px solid #2e4a62}"
           "td.num,th.num{text-align:right}"
           ".carimbo{display:inline-block;border:3px double #8c3b2e;"
           "color:#8c3b2e;padding:4px 14px;transform:rotate(-4deg);"
           "font-weight:bold;letter-spacing:2px;margin-top:16px}"
           ".nota{font-size:13px;color:#5a6d7d}"
           "a{color:#20507e}"
           "</style></head><body><div class=\"folha\">"
           "<h1>CADERNETA N. 379</h1>"
           "<p class=\"slogan\">teoria dos martingales — o jogo justo, "
           "em média</p>"
           "<p class=\"nota\">titular: o jogador &nbsp;·&nbsp; agência: "
           "127.0.0.1:3790 &nbsp;·&nbsp; saldo inicial: 10</p>"
           "<table><tr><th>lanç.</th><th>histórico</th>"
           "<th class=\"num\">débito</th><th class=\"num\">crédito</th>"
           "<th class=\"num\">saldo</th></tr>");
    for (int i = 1; i <= 14; i++) {
        double delta = [c saldoNoPasso:i] - [c saldoNoPasso:i - 1];
        printf("<tr><td>%02d</td><td>%s</td><td class=\"num\">%s</td>"
               "<td class=\"num\">%s</td><td class=\"num\">%s</td></tr>",
               i, delta > 0 ? "cara — ganhou a aposta" : "coroa — perdeu a aposta",
               delta > 0 ? "—" : "1", delta > 0 ? "1" : "—",
               br([c saldoNoPasso:i], 0));
    }
    printf("</table>"
           "<p class=\"nota\">E[saldo de amanhã | extrato até hoje] = "
           "saldo de hoje: é a definição de martingale, e nenhuma "
           "estratégia de parada muda essa média (Doob).</p>"
           "<p class=\"nota\">consultas: <a href=\"/api/resumo\">resumo</a> · "
           "<a href=\"/api/ruina\">ruína</a> · <a href=\"/api/parada\">"
           "parada</a> · <a href=\"/api/doob\">doob</a> · "
           "<a href=\"/api/opcao\">opção</a></p>"
           "<span class=\"carimbo\">SALDO CONFERIDO</span>"
           "</div></body></html>\n");
    [c libera];
    return 0;
}

/* ---------- API JSON ---------- */
static int api(int argc, char **argv) {
    if (argc < 3) {
        printf("{\"erro\":\"informe o nome da rota\"}\n");
        return 2;
    }
    const char *nome = argv[2];
    if (strcmp(nome, "resumo") == 0) {
        printf("{\"projeto\":\"ARA 379\",\"tema\":\"teoria dos martingales\","
               "\"linguagem\":\"Objective-C\",\"slogan\":\"O jogo justo, "
               "em média.\",\"versao\":\"1.0.0\"}\n");
    } else if (strcmp(nome, "ruina") == 0) {
        double p = argc > 3 ? strtod(argv[3], NULL) : 0.55;
        if (p <= 0 || p >= 1) {
            printf("{\"erro\":\"p fora de (0,1)\"}\n");
            return 2;
        }
        printf("{\"inicio\":10,\"meta\":20,\"p\":%.6f,"
               "\"prob_sucesso\":%.6f,\"duracao_media\":%.4f}\n", p,
               [Formulas probabilidadeDeSucessoInicio:10 meta:20
                                        probabilidade:p],
               [Formulas duracaoEsperadaInicio:10 meta:20 probabilidade:p]);
    } else if (strcmp(nome, "parada") == 0) {
        double eSaldo, eTempo, pTopo;
        [Formulas paradaOpcionalBarreira:3 passos:60 probabilidade:0.5
                        esperancaSaldo:&eSaldo esperancaTempo:&eTempo
                       probBaterTopo:&pTopo];
        printf("{\"barreira\":3,\"passos_max\":60,\"esperanca_saldo\":%.6f,"
               "\"esperanca_tempo\":%.4f,\"prob_topo\":%.4f}\n",
               eSaldo, eTempo, pTopo);
    } else if (strcmp(nome, "doob") == 0) {
        double cruz = [Formulas esperancaCruzamentosDe:-1 ate:1 passos:10
                                         probabilidade:0.5];
        double cota = [Formulas esperancaParteNegativaAbaixoDe:-1 passos:10
                                                 probabilidade:0.5] / 2.0;
        printf("{\"esperanca_cruzamentos\":%.6f,\"cota_doob\":%.6f,"
               "\"esperanca_M10\":%.6f}\n", cruz, cota,
               [Formulas esperancaFuncao:1 passos:10 probabilidade:0.5]);
    } else if (strcmp(nome, "wald") == 0) {
        printf("{\"p\":0.6,\"esperanca_wald_8\":%.6f,"
               "\"esperanca_exponencial_10\":%.6f,\"tanh_teta\":%.6f}\n",
               [Formulas esperancaFuncao:2 passos:8 probabilidade:0.6],
               [Formulas esperancaFuncao:3 passos:10 probabilidade:0.5],
               tanh(0.5));
    } else if (strcmp(nome, "azuma") == 0) {
        int n = argc > 3 ? atoi(argv[3]) : 100;
        if (n < 1 || n > 100000) {
            printf("{\"erro\":\"n fora da faixa\"}\n");
            return 2;
        }
        printf("{\"n\":%d,\"desvio\":20,\"cota\":%.6f}\n", n,
               [Formulas limiteAzumaPassos:n desvio:20]);
    } else if (strcmp(nome, "opcao") == 0) {
        int n = argc > 3 ? atoi(argv[3]) : 2;
        if (n < 1 || n > 1000) {
            printf("{\"erro\":\"passos fora da faixa\"}\n");
            return 2;
        }
        printf("{\"spot\":100,\"strike\":100,\"u\":1.1,\"d\":0.9,\"r\":0.05,"
               "\"passos\":%d,\"q_estrela\":%.6f,\"call\":%.6f,\"put\":%.6f,"
               "\"delta\":%.6f}\n", n,
               [Formulas qEstrelaSobe:1.1 desce:0.9 taxa:0.05],
               [Formulas precoOpcaoSpot:100 strike:100 sobe:1.1 desce:0.9
                                   taxa:0.05 passos:n ehCall:YES],
               [Formulas precoOpcaoSpot:100 strike:100 sobe:1.1 desce:0.9
                                   taxa:0.05 passos:n ehCall:NO],
               [Formulas deltaOpcaoSpot:100 strike:100 sobe:1.1 desce:0.9
                                   taxa:0.05 passos:n ehCall:YES]);
    } else if (strcmp(nome, "passeio") == 0) {
        unsigned long long semente =
            argc > 3 ? strtoull(argv[3], NULL, 10) : 379;
        Passeio *c = [Passeio simulaComSemente:semente passos:100
                                 probabilidade:0.5 saldoInicial:0];
        printf("{\"semente\":%llu,\"passos\":100,\"saldo_final\":%.0f,"
               "\"maximo\":%.0f,\"minimo\":%.0f}\n",
               semente, [c saldoFinal], [c maximo], [c minimo]);
        [c libera];
    } else {
        printf("{\"erro\":\"rota desconhecida\"}\n");
        return 3;
    }
    return 0;
}

/* ---------- autoteste ---------- */
static int total = 0, falhas = 0;
#define CONFERE(cond) do { total++; if (!(cond)) { falhas++; \
    printf("FALHOU linha %d: %s\n", __LINE__, #cond); } } while (0)
#define PERTO(a, b, tol) (fabs((a) - (b)) < (tol))

static int autoteste(void) {
    /* ruína do jogador */
    CONFERE(PERTO([Formulas probabilidadeDeSucessoInicio:10 meta:20
                                           probabilidade:0.5], 0.5, 1e-12));
    CONFERE(PERTO([Formulas probabilidadeDeSucessoInicio:10 meta:20
                                           probabilidade:0.55],
                  0.881499, 1e-6));
    CONFERE(PERTO([Formulas probabilidadeDeSucessoInicio:10 meta:20
                                           probabilidade:0.45],
                  0.118501, 1e-6));
    CONFERE(PERTO([Formulas probabilidadeDeSucessoInicio:5 meta:10
                                           probabilidade:0.6],
                  0.883636, 1e-6));
    CONFERE(PERTO([Formulas duracaoEsperadaInicio:10 meta:20
                                    probabilidade:0.5], 100.0, 1e-9));
    CONFERE(PERTO([Formulas duracaoEsperadaInicio:10 meta:20
                                    probabilidade:0.55], 76.2999, 1e-3));
    CONFERE(PERTO([Formulas duracaoEsperadaInicio:10 meta:20
                                    probabilidade:0.45], 76.2999, 1e-3));
    CONFERE([Formulas probabilidadeDeSucessoInicio:0 meta:20
                                     probabilidade:0.6] == 0.0);
    CONFERE([Formulas probabilidadeDeSucessoInicio:20 meta:20
                                     probabilidade:0.6] == 1.0);
    CONFERE([Formulas probabilidadeDeSucessoInicio:15 meta:20
                                     probabilidade:0.55] >
            [Formulas probabilidadeDeSucessoInicio:10 meta:20
                                     probabilidade:0.55]);
    /* simetria p <-> 1-p espelhando i */
    CONFERE(PERTO([Formulas probabilidadeDeSucessoInicio:10 meta:20
                                           probabilidade:0.55] +
                  [Formulas probabilidadeDeSucessoInicio:10 meta:20
                                           probabilidade:0.45], 1.0, 1e-9));
    /* parada opcional exata */
    double eSaldo, eTempo, pTopo;
    [Formulas paradaOpcionalBarreira:3 passos:60 probabilidade:0.5
                    esperancaSaldo:&eSaldo esperancaTempo:&eTempo
                   probBaterTopo:&pTopo];
    CONFERE(PERTO(eSaldo, 0.0, 1e-9));
    CONFERE(PERTO(pTopo, 0.5, 1e-3));
    CONFERE(eTempo > 8.0 && eTempo < 9.5);   /* ~a^2 = 9 sem o teto */
    [Formulas paradaOpcionalBarreira:2 passos:40 probabilidade:0.5
                    esperancaSaldo:&eSaldo esperancaTempo:&eTempo
                   probBaterTopo:&pTopo];
    CONFERE(PERTO(eSaldo, 0.0, 1e-9));
    CONFERE(PERTO(eTempo, 4.0, 0.01));
    [Formulas paradaOpcionalBarreira:3 passos:60 probabilidade:0.6
                    esperancaSaldo:&eSaldo esperancaTempo:&eTempo
                   probBaterTopo:&pTopo];
    CONFERE(eSaldo > 1.5);                   /* com deriva, sobe */
    CONFERE(pTopo > 0.75);
    /* esperanças na árvore: martingales têm média constante */
    CONFERE(PERTO([Formulas esperancaFuncao:0 passos:10 probabilidade:0.5],
                  0.0, 1e-9));
    CONFERE(PERTO([Formulas esperancaFuncao:0 passos:10 probabilidade:0.6],
                  2.0, 1e-9));               /* deriva (2p-1)n */
    CONFERE(PERTO([Formulas esperancaFuncao:1 passos:10 probabilidade:0.5],
                  0.0, 1e-9));               /* Doob: S^2 - n */
    CONFERE(PERTO([Formulas esperancaFuncao:1 passos:7 probabilidade:0.5],
                  0.0, 1e-9));
    CONFERE(PERTO([Formulas esperancaFuncao:2 passos:8 probabilidade:0.6],
                  1.0, 1e-9));               /* Wald */
    CONFERE(PERTO([Formulas esperancaFuncao:2 passos:5 probabilidade:0.3],
                  1.0, 1e-9));
    CONFERE(PERTO([Formulas esperancaFuncao:3 passos:10 probabilidade:0.5],
                  1.0, 1e-9));               /* exponencial */
    CONFERE(PERTO([Formulas esperancaFuncao:4 passos:10 probabilidade:0.5],
                  1.0, 1e-9));               /* exemplo L1 */
    CONFERE(PERTO([Formulas waldSaldo:0 probabilidade:0.6], 1.0, 1e-12));
    CONFERE(PERTO(0.6 * [Formulas waldSaldo:1 probabilidade:0.6] +
                  0.4 * [Formulas waldSaldo:-1 probabilidade:0.6],
                  1.0, 1e-12));
    CONFERE(PERTO([Formulas exponencialSaldo:0 passos:0 teta:0.5], 1.0, 1e-12));
    /* cruzamentos de Doob */
    double cruz = [Formulas esperancaCruzamentosDe:-1 ate:1 passos:10
                                     probabilidade:0.5];
    double cota = [Formulas esperancaParteNegativaAbaixoDe:-1 passos:10
                                             probabilidade:0.5] / 2.0;
    CONFERE(PERTO(cruz, 0.065430, 1e-6));
    CONFERE(PERTO(cota, 0.426758, 1e-6));
    CONFERE(cruz <= cota);
    CONFERE(PERTO([Formulas esperancaCruzamentosDe:-1 ate:1 passos:6
                                     probabilidade:0.5], 0.015625, 1e-9));
    CONFERE([Formulas esperancaCruzamentosDe:-2 ate:2 passos:10
                               probabilidade:0.5] < cruz);
    /* L1: fechado converge, exemplo 2^n não */
    double d0 = [Formulas distanciaL1FechadoPasso:0 horizonte:10];
    double d5 = [Formulas distanciaL1FechadoPasso:5 horizonte:10];
    double d10 = [Formulas distanciaL1FechadoPasso:10 horizonte:10];
    CONFERE(d0 > d5 && d5 > d10);
    CONFERE(PERTO(d10, 0.0, 1e-12));
    CONFERE(d0 < 0.51 && d0 > 0.4);
    /* Azuma-Hoeffding */
    CONFERE(PERTO([Formulas limiteAzumaPassos:100 desvio:20],
                  0.270671, 1e-6));
    CONFERE([Formulas limiteAzumaPassos:100 desvio:0] == 1.0);
    CONFERE([Formulas limiteAzumaPassos:100 desvio:30] <
            [Formulas limiteAzumaPassos:100 desvio:20]);
    CONFERE([Formulas limiteAzumaPassos:400 desvio:20] >
            [Formulas limiteAzumaPassos:100 desvio:20]);
    /* CRR neutro ao risco */
    CONFERE(PERTO([Formulas qEstrelaSobe:1.1 desce:0.9 taxa:0.05],
                  0.75, 1e-12));
    CONFERE(PERTO([Formulas qEstrelaSobe:1.1 desce:0.9 taxa:0.0],
                  0.5, 1e-12));
    CONFERE(PERTO([Formulas precoOpcaoSpot:100 strike:100 sobe:1.1 desce:0.9
                                      taxa:0.0 passos:2 ehCall:YES],
                  5.25, 1e-9));
    CONFERE(PERTO([Formulas precoOpcaoSpot:100 strike:100 sobe:1.1 desce:0.9
                                      taxa:0.05 passos:2 ehCall:YES],
                  10.714286, 1e-6));
    /* paridade put-call: C - P = S0 - K/(1+r)^n */
    double call = [Formulas precoOpcaoSpot:100 strike:100 sobe:1.1 desce:0.9
                                      taxa:0.05 passos:5 ehCall:YES];
    double put = [Formulas precoOpcaoSpot:100 strike:100 sobe:1.1 desce:0.9
                                     taxa:0.05 passos:5 ehCall:NO];
    CONFERE(PERTO(call - put, 100 - 100 / pow(1.05, 5), 1e-9));
    double delta = [Formulas deltaOpcaoSpot:100 strike:100 sobe:1.1 desce:0.9
                                       taxa:0.05 passos:2 ehCall:YES];
    CONFERE(delta > 0 && delta < 1);
    /* replicação: delta*S + caixa reproduz a call nos dois nós */
    double vSobe = [Formulas precoOpcaoSpot:110 strike:100 sobe:1.1 desce:0.9
                                       taxa:0.05 passos:1 ehCall:YES];
    double vDesce = [Formulas precoOpcaoSpot:90 strike:100 sobe:1.1 desce:0.9
                                        taxa:0.05 passos:1 ehCall:YES];
    double caixa = (vDesce - delta * 90) / 1.05;
    CONFERE(PERTO(delta * 110 + caixa * 1.05, vSobe, 1e-9));
    CONFERE(PERTO(delta * 100 + caixa,
                  [Formulas precoOpcaoSpot:100 strike:100 sobe:1.1 desce:0.9
                                      taxa:0.05 passos:2 ehCall:YES], 1e-9));
    /* preço cresce com passos/volatilidade de forma sã */
    CONFERE([Formulas precoOpcaoSpot:100 strike:100 sobe:1.2 desce:0.85
                                taxa:0.05 passos:10 ehCall:YES] > call);
    /* RNG determinístico e passeio */
    Aleatorio *a1 = [[Aleatorio alloc] initComSemente:379];
    Aleatorio *a2 = [[Aleatorio alloc] initComSemente:379];
    BOOL iguais = YES, naFaixa = YES;
    for (int i = 0; i < 1000; i++) {
        double x = [a1 proximoDouble], y = [a2 proximoDouble];
        if (x != y) iguais = NO;
        if (x < 0 || x >= 1) naFaixa = NO;
    }
    CONFERE(iguais);
    CONFERE(naFaixa);
    [a1 libera]; [a2 libera];
    Passeio *c1 = [Passeio simulaComSemente:379 passos:100
                              probabilidade:0.5 saldoInicial:0];
    Passeio *c2 = [Passeio simulaComSemente:379 passos:100
                              probabilidade:0.5 saldoInicial:0];
    CONFERE([c1 saldoFinal] == [c2 saldoFinal]);
    CONFERE([c1 passos] == 100);
    CONFERE([c1 maximo] >= [c1 saldoFinal] && [c1 minimo] <= [c1 saldoFinal]);
    CONFERE(fabs(fmod([c1 saldoFinal], 2.0)) == 0.0); /* paridade */
    /* média de muitos saldos finais ~ 0 (jogo justo) */
    double soma = 0;
    for (int s = 0; s < 200; s++) {
        Passeio *c = [Passeio simulaComSemente:(unsigned long long)(1000 + s)
                                       passos:100 probabilidade:0.5
                                 saldoInicial:0];
        soma += [c saldoFinal];
        [c libera];
    }
    CONFERE(fabs(soma / 200.0) < 3.0);
    /* cruzamentos numa trajetória feita à mão */
    Passeio *manual = [[Passeio alloc] initComSaldoInicial:0 capacidade:16];
    const double deltas[] = {-2, 4, -4, 4, -1};
    for (int i = 0; i < 5; i++) [manual registraPasso:deltas[i]];
    CONFERE([manual cruzamentosDe:-1 ate:1] == 2);
    CONFERE([manual saldoFinal] == 1.0);
    CONFERE([manual maximo] == 2.0 && [manual minimo] == -2.0);
    [manual libera]; [c1 libera]; [c2 libera];
    /* formatação pt-BR */
    char tmp[64];
    formataBR(tmp, sizeof(tmp), 0.881499, 6);
    CONFERE(strcmp(tmp, "0,881499") == 0);
    formataBR(tmp, sizeof(tmp), -0.0000001, 6);
    CONFERE(strcmp(tmp, "0,000000") == 0);
    printf("autoteste: %d/%d verificações passaram\n",
           total - falhas, total);
    return falhas ? 1 : 0;
}

int main(int argc, char **argv) {
    if (argc < 2) return uso();
    const char *cmd = argv[1];
    if (strcmp(cmd, "--version") == 0 || strcmp(cmd, "versao") == 0) {
        printf("ARA 379 1.0.0\n");
        return 0;
    }
    if (strcmp(cmd, "demo") == 0) return demo();
    if (strcmp(cmd, "passeio") == 0) return cmdPasseio(argc, argv);
    if (strcmp(cmd, "ruina") == 0) return cmdRuina(argc, argv);
    if (strcmp(cmd, "parada") == 0) return cmdParada();
    if (strcmp(cmd, "doob") == 0) return cmdDoob();
    if (strcmp(cmd, "wald") == 0) return cmdWald();
    if (strcmp(cmd, "azuma") == 0) return cmdAzuma(argc, argv);
    if (strcmp(cmd, "opcao") == 0) return cmdOpcao(argc, argv);
    if (strcmp(cmd, "grafico") == 0) return grafico();
    if (strcmp(cmd, "logo") == 0) return logo();
    if (strcmp(cmd, "pagina") == 0) return pagina();
    if (strcmp(cmd, "api") == 0) return api(argc, argv);
    if (strcmp(cmd, "autoteste") == 0) return autoteste();
    if (strcmp(cmd, "ajuda") == 0 || strcmp(cmd, "--help") == 0) return uso();
    fprintf(stderr, "comando desconhecido: %s (tente 'ajuda')\n", cmd);
    return 2;
}
