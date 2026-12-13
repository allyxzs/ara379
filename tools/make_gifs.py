#!/usr/bin/env python3
"""Gera assets/demo.gif (~15 s) e assets/print.png (820x460) do ARA 379.

Identidade: extrato antigo de caderneta de poupança — papel creme
pautado, margem vermelha, tinta azul de caneta, carimbo no fim.
A trajetória é a mesma do núcleo (semente 379, xorshift64*), replicada
aqui só para desenhar; os números conferem com `bin/ara379 passeio`.
"""
from PIL import Image, ImageDraw, ImageFont

L, A = 820, 460
PAPEL = (247, 241, 220)
PAUTA = (185, 200, 216)
MARGEM = (201, 106, 94)
TINTA = (32, 80, 126)
ESCURO = (46, 74, 98)
VERMELHO = (140, 59, 46)
CINZA = (107, 124, 140)

def fonte(tamanho, negrito=False):
    nome = "DejaVuSansMono-Bold.ttf" if negrito else "DejaVuSansMono.ttf"
    for base in ("/usr/share/fonts/truetype/dejavu/", "/usr/share/fonts/"):
        try:
            return ImageFont.truetype(base + nome, tamanho)
        except OSError:
            continue
    return ImageFont.load_default()

def trajetoria(semente=379, passos=100):
    """xorshift64* idêntico ao de src/Martingales.m (classe Aleatorio)."""
    mascara = (1 << 64) - 1
    estado = semente
    def proximo():
        nonlocal estado
        x = estado
        x ^= x >> 12; x &= mascara
        x ^= (x << 25) & mascara; x &= mascara
        x ^= x >> 27
        estado = x
        return (x * 2685821657736338717) & mascara
    for _ in range(8):
        proximo()
    saldos = [0]
    for _ in range(passos):
        u = (proximo() >> 11) / 9007199254740992.0
        saldos.append(saldos[-1] + (1 if u < 0.5 else -1))
    return saldos

SALDOS = trajetoria()

def folha():
    img = Image.new("RGB", (L, A), (232, 224, 200))
    d = ImageDraw.Draw(img)
    d.rectangle([18, 14, L - 18, A - 14], fill=PAPEL, outline=(201, 188, 150))
    for y in range(58, A - 20, 28):
        d.line([18, y, L - 18, y], fill=PAUTA)
    d.line([76, 14, 76, A - 14], fill=MARGEM, width=2)
    # furos de fichário
    for y in (70, 230, 390):
        d.ellipse([34, y - 9, 52, y + 9], fill=(232, 224, 200),
                  outline=(180, 168, 132))
    d.text((92, 26), "CADERNETA N. 379 — extrato do jogo justo",
           font=fonte(19, True), fill=ESCURO)
    return img, d

def desenha(ate, carimbo=False):
    img, d = folha()
    # lançamentos (últimos 9)
    d.text((92, 62), "lanc.  historico              debito  credito   saldo",
           font=fonte(14, True), fill=ESCURO)
    inicio = max(1, ate - 8)
    y = 90
    for i in range(inicio, ate + 1):
        delta = SALDOS[i] - SALDOS[i - 1]
        hist = "cara - ganhou a aposta" if delta > 0 else "coroa - perdeu a aposta"
        deb = "1" if delta < 0 else "-"
        cred = "1" if delta > 0 else "-"
        d.text((92, y), f"{i:4d}   {hist:24s} {deb:>4s}    {cred:>4s}    {SALDOS[i]:4d}",
               font=fonte(14), fill=TINTA if delta > 0 else VERMELHO)
        y += 28
    # gráfico do saldo embaixo
    gx0, gy0, gx1, gy1 = 92, 356, L - 48, 428
    zero = (gy0 + gy1) // 2
    d.line([gx0, zero, gx1, zero], fill=MARGEM, width=1)
    d.text((gx0, gy0 - 20), "saldo ao longo dos lancamentos (martingale)",
           font=fonte(12), fill=CINZA)
    pontos = []
    for i in range(ate + 1):
        x = gx0 + i * (gx1 - gx0) / 100
        yy = zero - SALDOS[i] * 2.0
        pontos.append((x, max(gy0, min(gy1, yy))))
    if len(pontos) > 1:
        d.line(pontos, fill=TINTA, width=2)
    if pontos:
        x, yy = pontos[-1]
        d.ellipse([x - 4, yy - 4, x + 4, yy + 4], fill=VERMELHO)
    d.text((gx1 - 150, gy0 - 20), f"saldo: {SALDOS[ate]}",
           font=fonte(14, True), fill=ESCURO)
    if carimbo:
        selo = Image.new("RGBA", (300, 64), (0, 0, 0, 0))
        ds = ImageDraw.Draw(selo)
        ds.rectangle([4, 4, 296, 60], outline=VERMELHO + (255,), width=3)
        ds.rectangle([10, 10, 290, 54], outline=VERMELHO + (255,), width=1)
        ds.text((28, 20), "SALDO CONFERIDO", font=fonte(22, True),
                fill=VERMELHO + (255,))
        selo = selo.rotate(4, expand=True, resample=Image.BICUBIC)
        img.paste(selo, (L - 360, 250), selo)
    return img

def main():
    quadros = []
    for ate in range(0, 101, 2):          # 51 quadros de lançamentos
        quadros.append(desenha(ate))
    for _ in range(12):                    # pausa com carimbo
        quadros.append(desenha(100, carimbo=True))
    quadros[0].save("assets/demo.gif", save_all=True,
                    append_images=quadros[1:], duration=240, loop=0)
    desenha(100, carimbo=True).save("assets/print.png")
    print(f"demo.gif: {len(quadros)} quadros x 240ms = "
          f"{len(quadros) * 240 / 1000:.1f}s; print.png 820x460")
    print("saldo final da trajetoria:", SALDOS[-1])

if __name__ == "__main__":
    main()
