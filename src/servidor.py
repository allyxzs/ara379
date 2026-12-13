#!/usr/bin/env python3
"""Servidor mínimo do ARA 379: despachante HTTP em Python (só stdlib).

O núcleo matemático é Objective-C (src/Martingales.m + src/main.m);
este arquivo só recebe a requisição, chama `bin/ara379 pagina|api ...`
e devolve o que o núcleo gerou. Escuta só em 127.0.0.1, porta 3790
(ou a porta passada como argumento).

Rotas:
  GET /                              página-extrato (HTML do núcleo)
  GET /api/resumo|parada|doob|wald   JSON
  GET /api/ruina?valor=0.55          JSON (p da moeda)
  GET /api/azuma?valor=100           JSON (n passos)
  GET /api/opcao?valor=2             JSON (passos da árvore)
  GET /api/passeio?valor=379         JSON (semente)
Parâmetro inválido → 400; rota desconhecida → 404; método ≠ GET → 405.
"""
import os
import subprocess
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BIN = os.path.join(RAIZ, "bin", "ara379")

ROTAS_SIMPLES = {"resumo", "parada", "doob", "wald"}
ROTAS_PARAM = {"ruina", "azuma", "opcao", "passeio"}


def nucleo(*args):
    """Roda o binário Objective-C e devolve (código de saída, stdout)."""
    r = subprocess.run([BIN, *args], capture_output=True, timeout=60)
    return r.returncode, r.stdout


class Manipulador(BaseHTTPRequestHandler):
    def responde(self, codigo, tipo, corpo):
        if isinstance(corpo, str):
            corpo = corpo.encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", tipo)
        self.send_header("Content-Length", str(len(corpo)))
        self.end_headers()
        self.wfile.write(corpo)

    def erro(self, codigo, mensagem):
        corpo = ('{"erro":"%s"}\n' % mensagem).encode("utf-8")
        self.responde(codigo, "application/json; charset=utf-8", corpo)

    def do_GET(self):
        url = urlparse(self.path)
        caminho = url.path
        params = parse_qs(url.query)
        if caminho == "/":
            codigo, corpo = nucleo("pagina")
            if codigo == 0:
                self.responde(200, "text/html; charset=utf-8", corpo)
            else:
                self.erro(500, "falha no núcleo Objective-C")
            return
        if caminho.startswith("/api/"):
            nome = caminho[len("/api/"):]
            if nome in ROTAS_SIMPLES:
                codigo, corpo = nucleo("api", nome)
            elif nome in ROTAS_PARAM:
                param = params.get("valor", [""])[0]
                args = ["api", nome] + ([param] if param else [])
                codigo, corpo = nucleo(*args)
            else:
                self.erro(404, "rota desconhecida")
                return
            if codigo == 0:
                self.responde(200, "application/json; charset=utf-8", corpo)
            elif codigo == 2:
                self.responde(400, "application/json; charset=utf-8", corpo)
            elif codigo == 3:
                self.responde(404, "application/json; charset=utf-8", corpo)
            else:
                self.erro(500, "falha no núcleo Objective-C")
            return
        self.erro(404, "rota desconhecida")

    def metodo_nao_permitido(self):
        self.erro(405, "método não permitido; use GET")

    do_POST = metodo_nao_permitido
    do_PUT = metodo_nao_permitido
    do_DELETE = metodo_nao_permitido
    do_PATCH = metodo_nao_permitido

    def log_message(self, formato, *args):
        sys.stderr.write("%s - %s\n" % (self.address_string(),
                                        formato % args))


def main():
    porta = int(sys.argv[1]) if len(sys.argv) > 1 else 3790
    servidor = HTTPServer(("127.0.0.1", porta), Manipulador)
    print("ARA 379 em http://127.0.0.1:%d/ (só localhost)" % porta,
          flush=True)
    try:
        servidor.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
