/* ARA 379 — núcleo de teoria dos martingales em Objective-C puro
 * (runtime GNU + libc, sem Foundation). Ver Martingales.h. */
#import "Martingales.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void formataBR(char *destino, size_t tamanho, double valor, int casas) {
    char formato[16];
    snprintf(formato, sizeof(formato), "%%.%df", casas);
    snprintf(destino, tamanho, formato, valor);
    for (char *c = destino; *c; c++)
        if (*c == '.') *c = ',';
    if (strcmp(destino, "-0") == 0 ||
        (destino[0] == '-' && strtod(destino, NULL) == 0.0))
        memmove(destino, destino + 1, strlen(destino));
}

/* ================= Raiz ================= */
@implementation Raiz
+ (id)alloc { return class_createInstance(self, 0); }
- (id)init { return self; }
- (void)libera { object_dispose(self); }
- (Class)classe { return isa; }
@end

/* ================= Aleatorio ================= */
@implementation Aleatorio
- (id)initComSemente:(unsigned long long)semente {
    self = [super init];
    estado = semente ? semente : 88172645463325252ULL;
    /* aquece o gerador para sementes pequenas não saírem correlatas */
    for (int i = 0; i < 8; i++) [self proximoInteiro];
    return self;
}
- (unsigned long long)proximoInteiro {
    unsigned long long x = estado;
    x ^= x >> 12;
    x ^= x << 25;
    x ^= x >> 27;
    estado = x;
    return x * 2685821657736338717ULL;
}
- (double)proximoDouble {
    return (double)([self proximoInteiro] >> 11) *
           (1.0 / 9007199254740992.0);
}
- (BOOL)moedaComProbabilidade:(double)p {
    return [self proximoDouble] < p;
}
@end

/* ================= Passeio ================= */
@implementation Passeio
- (id)initComSaldoInicial:(double)inicial capacidade:(int)cap {
    self = [super init];
    capacidade = cap > 0 ? cap : 16;
    saldos = malloc(sizeof(double) * (size_t)(capacidade + 1));
    saldos[0] = inicial;
    passos = 0;
    return self;
}
- (void)registraPasso:(double)delta {
    if (passos >= capacidade) {
        capacidade *= 2;
        saldos = realloc(saldos, sizeof(double) * (size_t)(capacidade + 1));
    }
    saldos[passos + 1] = saldos[passos] + delta;
    passos++;
}
- (int)passos { return passos; }
- (double)saldoFinal { return saldos[passos]; }
- (double)saldoNoPasso:(int)n {
    if (n < 0) n = 0;
    if (n > passos) n = passos;
    return saldos[n];
}
- (double)maximo {
    double m = saldos[0];
    for (int i = 1; i <= passos; i++) if (saldos[i] > m) m = saldos[i];
    return m;
}
- (double)minimo {
    double m = saldos[0];
    for (int i = 1; i <= passos; i++) if (saldos[i] < m) m = saldos[i];
    return m;
}
- (int)cruzamentosDe:(double)a ate:(double)b {
    int total = 0;
    BOOL abaixo = NO;
    for (int i = 0; i <= passos; i++) {
        if (saldos[i] < a) abaixo = YES;
        else if (saldos[i] > b && abaixo) { total++; abaixo = NO; }
    }
    return total;
}
+ (Passeio *)simulaComSemente:(unsigned long long)semente
                       passos:(int)n probabilidade:(double)p
                saldoInicial:(double)inicial {
    Aleatorio *rng = [[Aleatorio alloc] initComSemente:semente];
    Passeio *caminho = [[Passeio alloc] initComSaldoInicial:inicial
                                                 capacidade:n];
    for (int i = 0; i < n; i++)
        [caminho registraPasso:([rng moedaComProbabilidade:p] ? 1.0 : -1.0)];
    [rng libera];
    return caminho;
}
@end

/* ================= Formulas ================= */
@implementation Formulas

+ (double)probabilidadeDeSucessoInicio:(int)i meta:(int)N
                         probabilidade:(double)p {
    if (i <= 0) return 0.0;
    if (i >= N) return 1.0;
    if (fabs(p - 0.5) < 1e-12) return (double)i / (double)N;
    double r = (1.0 - p) / p;
    return (1.0 - pow(r, i)) / (1.0 - pow(r, N));
}

+ (double)duracaoEsperadaInicio:(int)i meta:(int)N
                  probabilidade:(double)p {
    if (i <= 0 || i >= N) return 0.0;
    if (fabs(p - 0.5) < 1e-12) return (double)i * (double)(N - i);
    double sucesso = [self probabilidadeDeSucessoInicio:i meta:N
                                          probabilidade:p];
    return (i - N * sucesso) / ((1.0 - p) - p);
}

+ (double)limiteAzumaPassos:(int)n desvio:(double)t {
    double cota = 2.0 * exp(-(t * t) / (2.0 * n));
    return cota > 1.0 ? 1.0 : cota;
}

+ (double)waldSaldo:(double)s probabilidade:(double)p {
    return pow((1.0 - p) / p, s);
}

+ (double)exponencialSaldo:(double)s passos:(int)n teta:(double)t {
    return exp(t * s - n * log(cosh(t)));
}

+ (double)qEstrelaSobe:(double)u desce:(double)d taxa:(double)r {
    return ((1.0 + r) - d) / (u - d);
}

+ (double)precoOpcaoSpot:(double)s0 strike:(double)k sobe:(double)u
                    desce:(double)d taxa:(double)r passos:(int)n
                   ehCall:(BOOL)call {
    double q = [self qEstrelaSobe:u desce:d taxa:r];
    double *valores = malloc(sizeof(double) * (size_t)(n + 1));
    for (int j = 0; j <= n; j++) {
        double spot = s0 * pow(u, j) * pow(d, n - j);
        double payoff = call ? spot - k : k - spot;
        valores[j] = payoff > 0 ? payoff : 0.0;
    }
    for (int passo = n - 1; passo >= 0; passo--)
        for (int j = 0; j <= passo; j++)
            valores[j] = (q * valores[j + 1] + (1.0 - q) * valores[j]) /
                         (1.0 + r);
    double preco = valores[0];
    free(valores);
    return preco;
}

+ (double)deltaOpcaoSpot:(double)s0 strike:(double)k sobe:(double)u
                    desce:(double)d taxa:(double)r passos:(int)n
                   ehCall:(BOOL)call {
    if (n < 1) return 0.0;
    double vSobe = [self precoOpcaoSpot:s0 * u strike:k sobe:u desce:d
                                   taxa:r passos:n - 1 ehCall:call];
    double vDesce = [self precoOpcaoSpot:s0 * d strike:k sobe:u desce:d
                                    taxa:r passos:n - 1 ehCall:call];
    return (vSobe - vDesce) / (s0 * u - s0 * d);
}

/* programação dinâmica exata na árvore (estados = saldos) */
+ (void)paradaOpcionalBarreira:(int)a passos:(int)n
                 probabilidade:(double)p
              esperancaSaldo:(double *)eSaldo
              esperancaTempo:(double *)eTempo
             probBaterTopo:(double *)pTopo {
    int largura = 2 * a + 1;
    double *saldo = calloc(largura, sizeof(double));
    double *tempo = calloc(largura, sizeof(double));
    double *topo = calloc(largura, sizeof(double));
    for (int s = -a; s <= a; s++) {
        saldo[s + a] = s;                 /* teto de passos atingido */
        topo[s + a] = (s >= a) ? 1.0 : 0.0;
    }
    for (int t = 0; t < n; t++) {
        double *ns = malloc(largura * sizeof(double));
        double *nt = malloc(largura * sizeof(double));
        double *np = malloc(largura * sizeof(double));
        for (int s = -a; s <= a; s++) {
            if (s >= a || s <= -a) {
                ns[s + a] = saldo[s + a]; nt[s + a] = 0; np[s + a] = topo[s + a];
            } else {
                ns[s + a] = p * saldo[s + 1 + a] + (1 - p) * saldo[s - 1 + a];
                nt[s + a] = 1 + p * tempo[s + 1 + a] + (1 - p) * tempo[s - 1 + a];
                np[s + a] = p * topo[s + 1 + a] + (1 - p) * topo[s - 1 + a];
            }
        }
        free(saldo); free(tempo); free(topo);
        saldo = ns; tempo = nt; topo = np;
    }
    *eSaldo = saldo[a]; *eTempo = tempo[a]; *pTopo = topo[a];
    free(saldo); free(tempo); free(topo);
}

+ (double)esperancaCruzamentosDe:(double)a ate:(double)b
                          passos:(int)n probabilidade:(double)p {
    /* V[abaixo][saldo]: cruzamentos futuros esperados; saldo em [-n,n] */
    int largura = 2 * n + 1;
    double *v0 = calloc(largura, sizeof(double));
    double *v1 = calloc(largura, sizeof(double));
    for (int t = 0; t < n; t++) {
        double *n0 = malloc(largura * sizeof(double));
        double *n1 = malloc(largura * sizeof(double));
        for (int s = -n; s <= n; s++) {
            for (int abaixo = 0; abaixo <= 1; abaixo++) {
                double total = 0;
                for (int dir = -1; dir <= 1; dir += 2) {
                    double prob = dir > 0 ? p : 1 - p;
                    int ns2 = s + dir;
                    if (ns2 < -n) ns2 = -n;
                    if (ns2 > n) ns2 = n;
                    int nab = abaixo; double ganho = 0;
                    if (ns2 < a) nab = 1;
                    else if (ns2 > b && abaixo) { ganho = 1; nab = 0; }
                    total += prob * (ganho + (nab ? v1[ns2 + n] : v0[ns2 + n]));
                }
                if (abaixo) n1[s + n] = total; else n0[s + n] = total;
            }
        }
        free(v0); free(v1); v0 = n0; v1 = n1;
    }
    double e = v0[n];   /* saldo 0, ainda não esteve abaixo de a */
    free(v0); free(v1);
    return e;
}

+ (double)esperancaParteNegativaAbaixoDe:(double)a passos:(int)n
                           probabilidade:(double)p {
    double e = 0.0;
    for (int j = 0; j <= n; j++) {
        /* j subidas em n passos: saldo = 2j - n, prob. binomial */
        double logProb = lgamma(n + 1) - lgamma(j + 1) - lgamma(n - j + 1)
                         + j * log(p) + (n - j) * log(1.0 - p);
        double saldo = 2.0 * j - n;
        if (saldo < a) e += exp(logProb) * (a - saldo);
    }
    return e;
}

+ (double)esperancaFuncao:(int)codigo passos:(int)n
            probabilidade:(double)p {
    double e = 0.0;
    for (int j = 0; j <= n; j++) {
        double logProb = lgamma(n + 1) - lgamma(j + 1) - lgamma(n - j + 1)
                         + j * log(p) + (n - j) * log(1.0 - p);
        double saldo = 2.0 * j - n;
        double valor = 0.0;
        switch (codigo) {
            case 0: valor = saldo; break;
            case 1: valor = saldo * saldo - n; break;
            case 2: valor = [self waldSaldo:saldo probabilidade:p]; break;
            case 3: valor = [self exponencialSaldo:saldo passos:n
                                              teta:0.5]; break;
            case 4: valor = (j == n) ? pow(2.0, n) : 0.0; break;
        }
        e += exp(logProb) * valor;
    }
    return e;
}

/* P(S_N > 0 | S_n = s) com passeio justo: cauda binomial */
static double probFinalPositivo(int s, int restantes) {
    double prob = 0.0;
    for (int j = 0; j <= restantes; j++) {
        if (s + 2 * j - restantes > 0) {
            double logProb = lgamma(restantes + 1) - lgamma(j + 1)
                             - lgamma(restantes - j + 1)
                             - restantes * log(2.0);
            prob += exp(logProb);
        }
    }
    return prob;
}

+ (double)distanciaL1FechadoPasso:(int)n horizonte:(int)N {
    double e = 0.0;
    int restantes = N - n;
    for (int j = 0; j <= n; j++) {
        double logProb = lgamma(n + 1) - lgamma(j + 1) - lgamma(n - j + 1)
                         - n * log(2.0);
        int saldo = 2 * j - n;
        double y = probFinalPositivo(saldo, restantes);
        /* E[|y - Z| | F_n] = y(1-y) + (1-y)y = 2y(1-y) */
        e += exp(logProb) * 2.0 * y * (1.0 - y);
    }
    return e;
}
@end
