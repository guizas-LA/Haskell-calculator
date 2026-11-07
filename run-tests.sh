#!/bin/sh
# Testes de entrada/saída (Passo 6): diff vazio = sucesso.
set -e
cabal build -v0 calculadora
for i in test/io/input*.txt; do
  o=$(echo "$i" | sed 's/input/output/')
  if cabal run -v0 calculadora < "$i" | diff - "$o"; then
    echo "OK   $i"
  else
    echo "FALHOU $i"; exit 1
  fi
done
