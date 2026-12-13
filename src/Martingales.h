/* ARA 379 — Teoria dos martingales em Objective-C.
 *
 * Objective-C puro sobre o runtime GNU (libobjc) e a libc: sem
 * Foundation/GNUstep. A classe raiz `Raiz` é nossa (o Object do runtime
 * GNU não tem +alloc); todo o resto são classes de verdade, com
 * mensagens, herança e despacho dinâmico.
 *
 * Um martingale é o saldo de um jogo justo: sabendo todo o passado,
 * o saldo esperado amanhã é o saldo de hoje, E[X_{n+1}|F_n] = X_n.
 * Daí saem a ruína do jogador, a parada opcional de Doob, as
 * desigualdades de concentração e a precificação neutra ao risco.
 */
#ifndef MARTINGALES_H
#define MARTINGALES_H

#import <objc/Object.h>
#import <objc/runtime.h>
#include <stddef.h>

/* ---------- classe raiz mínima (sem Foundation) ---------- */
@interface Raiz {
    Class isa;
}
+ (id)alloc;
- (id)init;
- (void)libera;          /* object_dispose do runtime GNU */
- (Class)classe;
@end

/* ---------- gerador pseudoaleatório determinístico ---------- */
/* xorshift64* : mesma semente, mesma sequência, em qualquer máquina. */
@interface Aleatorio : Raiz {
    unsigned long long estado;
}
- (id)initComSemente:(unsigned long long)semente;
- (unsigned long long)proximoInteiro;
- (double)proximoDouble;              /* em [0,1) */
- (BOOL)moedaComProbabilidade:(double)p;
@end

/* ---------- uma trajetória (o extrato de um jogo) ---------- */
@interface Passeio : Raiz {
    double *saldos;       /* saldos[0..passos] */
    int passos;
    int capacidade;
}
- (id)initComSaldoInicial:(double)inicial capacidade:(int)cap;
- (void)registraPasso:(double)delta;
- (int)passos;
- (double)saldoFinal;
- (double)saldoNoPasso:(int)n;
- (double)maximo;
- (double)minimo;
/* cruzamentos ascendentes da faixa (a,b): quantas vezes o saldo
 * saiu de baixo de a e chegou acima de b (lema de Doob). */
- (int)cruzamentosDe:(double)a ate:(double)b;
/* simula o passeio simples: +1 com prob. p, -1 com prob. 1-p */
+ (Passeio *)simulaComSemente:(unsigned long long)semente
                       passos:(int)n probabilidade:(double)p
                saldoInicial:(double)inicial;
@end

/* ---------- fórmulas fechadas e enumeração exata ---------- */
@interface Formulas : Raiz
/* ruína do jogador: começa em i, para em 0 ou N, sobe com prob. p */
+ (double)probabilidadeDeSucessoInicio:(int)i meta:(int)N
                         probabilidade:(double)p;
+ (double)duracaoEsperadaInicio:(int)i meta:(int)N
                  probabilidade:(double)p;
/* Azuma-Hoeffding: diferenças limitadas por 1, n passos */
+ (double)limiteAzumaPassos:(int)n desvio:(double)t;
/* martingale de Wald: (q/p)^{S_n} tem esperança 1 */
+ (double)waldSaldo:(double)s probabilidade:(double)p;
/* martingale exponencial do passeio justo: exp(t S_n - n log cosh t) */
+ (double)exponencialSaldo:(double)s passos:(int)n teta:(double)t;
/* árvore binomial de Cox-Ross-Rubinstein */
+ (double)qEstrelaSobe:(double)u desce:(double)d taxa:(double)r;
+ (double)precoOpcaoSpot:(double)s0 strike:(double)k sobe:(double)u
                    desce:(double)d taxa:(double)r passos:(int)n
                   ehCall:(BOOL)call;
+ (double)deltaOpcaoSpot:(double)s0 strike:(double)k sobe:(double)u
                    desce:(double)d taxa:(double)r passos:(int)n
                   ehCall:(BOOL)call;
/* enumeração exata na árvore binomial (2^n folhas, n pequeno) */
/* parada opcional: para ao bater em +a ou -a, ou em n passos */
+ (void)paradaOpcionalBarreira:(int)a passos:(int)n
                 probabilidade:(double)p
              esperancaSaldo:(double *)eSaldo
              esperancaTempo:(double *)eTempo
             probBaterTopo:(double *)pTopo;
/* E[cruzamentos ascendentes de (a,b) em n passos do passeio] */
+ (double)esperancaCruzamentosDe:(double)a ate:(double)b
                          passos:(int)n probabilidade:(double)p;
/* E[(a - X_n)+] : o numerador da cota de Doob para cruzamentos */
+ (double)esperancaParteNegativaAbaixoDe:(double)a passos:(int)n
                           probabilidade:(double)p;
/* E[f(S_n)] por enumeração, f codificada: 0=S, 1=S^2-n, 2=Wald,
 * 3=exponencial(teta=0.5), 4=2^n 1{tudo cara} (exemplo L1) */
+ (double)esperancaFuncao:(int)codigo passos:(int)n
            probabilidade:(double)p;
/* martingale fechado Y_n = E[1{S_N>0}|F_n]: distância L1 a Z */
+ (double)distanciaL1FechadoPasso:(int)n horizonte:(int)N;
@end

/* formatação pt-BR: 1234.5 -> "1234,500000" (casas decimais dadas) */
void formataBR(char *destino, size_t tamanho, double valor, int casas);

#endif
