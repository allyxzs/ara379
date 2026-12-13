#!/bin/sh
# Testes do ARA 379: autoteste Objective-C + CLI + API + SVG determinístico.
set -u
cd "$(dirname "$0")/.." || exit 1
falhas=0
confere() { # confere <descricao> <padrao> <saida>
  if printf '%s' "$3" | grep -qF "$2"; then echo "ok - $1";
  else echo "FALHOU - $1 (esperava: $2)"; falhas=$((falhas+1)); fi
}
confere "versao" "ARA 379 1.0.0" "$(./bin/ara379 --version)"
SAIDA=$(./bin/ara379 autoteste) || falhas=$((falhas+1))
echo "$SAIDA"
confere "autoteste completo" "62/62" "$SAIDA"
DEMO=$(./bin/ara379 demo)
confere "demo ruina p=0,55" "0,881499" "$DEMO"
confere "demo ruina p=0,45" "0,118501" "$DEMO"
confere "demo parada opcional" "E[tempo] = 8,9983" "$DEMO"
confere "demo cruzamentos" "0,065430 <= cota de Doob 0,426758" "$DEMO"
confere "demo azuma" "0,270671" "$DEMO"
confere "demo call CRR" "call = 10,714286" "$DEMO"
confere "ruina comando" "duração média    = 76,2999" "$(./bin/ara379 ruina)"
confere "opcao put" "preço da put  = 1,417234" "$(./bin/ara379 opcao)"
confere "api resumo" '"linguagem":"Objective-C"' "$(./bin/ara379 api resumo)"
confere "api ruina" '"prob_sucesso":0.881499' "$(./bin/ara379 api ruina 0.55)"
confere "api opcao" '"call":10.714286' "$(./bin/ara379 api opcao 2)"
confere "pagina carimbo" "SALDO CONFERIDO" "$(./bin/ara379 pagina)"
./bin/ara379 api ruina 2 >/dev/null 2>&1; [ $? -eq 2 ] || { echo "FALHOU - api 400"; falhas=$((falhas+1)); }
./bin/ara379 api nada >/dev/null 2>&1; [ $? -eq 3 ] || { echo "FALHOU - api 404"; falhas=$((falhas+1)); }
./bin/ara379 grafico > /tmp/ara379-grafico.svg
cmp -s /tmp/ara379-grafico.svg assets/grafico.svg || { echo "FALHOU - grafico difere"; falhas=$((falhas+1)); }
./bin/ara379 logo > /tmp/ara379-logo.svg
cmp -s /tmp/ara379-logo.svg assets/logo.svg || { echo "FALHOU - logo difere"; falhas=$((falhas+1)); }
echo "grafico e logo byte a byte: ok"
if [ "$falhas" -eq 0 ]; then echo "todos os testes passaram"; else echo "$falhas falhas"; exit 1; fi
