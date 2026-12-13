# Makefile do ARA 379 — Teoria dos martingales em Objective-C.
# gcc/gobjc do sistema, ou extração local em ~/objc-ara379 (ver bin/ara379).

.PHONY: build test demo grafico logo serve clean

build:
	./bin/ara379 --version >/dev/null

test: build
	sh tests/testes.sh

demo: build
	./bin/ara379 demo

grafico: build
	./bin/ara379 grafico > assets/grafico.svg

logo: build
	./bin/ara379 logo > assets/logo.svg

serve: build
	python3 src/servidor.py 3790

clean:
	rm -rf build
