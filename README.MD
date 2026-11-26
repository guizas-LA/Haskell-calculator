# Calculadora Lógica em Haskell

Primeiro projeto de **Programação Funcional e em Lógica** (L.EIC, 2026/27, FEUP).

O objetivo é implementar uma *calculadora lógica*: um programa que lê proposições lógicas da entrada padrão, uma por linha, e classifica cada uma como:

| Classificação   | Significado                                                        |
|-----------------|--------------------------------------------------------------------|
| `TAUTOLOGY`     | a proposição é verdadeira para todas as atribuições de variáveis  |
| `CONTRADICTION` | a proposição é falsa para todas as atribuições de variáveis       |
| `CONTINGENT`    | a proposição pode ser verdadeira ou falsa, conforme as variáveis  |

O projeto parte da calculadora aritmética das aulas teóricas.

## Estrutura do projeto

```
.
├── calculadora-logica.cabal   -- configuração do cabal (só para desenvolvimento)
├── app/
│   └── Main.hs                -- main: lê as linhas e escreve a classificação
├── src/
│   ├── Parsing.hs             -- biblioteca de parsing das aulas (usar sem alterações)
│   ├── Syntax.hs              -- tipo Prop
│   ├── Parser.hs              -- Tarefa 1: parser de proposições (parseProp)
│   └── Evaluator.hs           -- Tarefa 2: tabela de verdade e classify
├── test/
│   ├── Spec.hs                -- testes automáticos (parser e classify)
│   └── io/                    -- ficheiros de entrada/saída esperada
├── run-tests.sh               -- compara a saída do programa com test/io/
└── submit/
    └── Main.hs                -- ficheiro único para submeter no Codex (feito no fim)
```

O desenvolvimento é feito em vários módulos. Para a submissão, o Codex só aceita um ficheiro
(`module Main`, que faz `import Parsing`), por isso no fim os módulos `Syntax`, `Parser`,
`Evaluator` e `app/Main.hs` são juntos em `submit/Main.hs`. O `Parsing.hs` não é submetido.

## Sintaxe das proposições

As proposições são representadas pelo tipo:

```haskell
data Prop = Const Bool        -- constantes (T / F)
          | Var Char          -- variáveis
          | And Prop Prop     -- conjunção
          | Or Prop Prop      -- disjunção
          | Not Prop          -- negação
```

| Símbolo   | Significado                          |
|-----------|--------------------------------------|
| `T` / `F` | constantes verdadeiro / falso        |
| `a`–`z`   | variáveis (uma letra minúscula)      |
| `!`       | negação                              |
| `&`       | conjunção                            |
| `\|`      | disjunção                            |
| `( )`     | agrupamento                          |

A conjunção tem maior precedência do que a disjunção, e ambas associam à esquerda (por exemplo, `x|y&z` lê-se `x|(y&z)`).

### Gramática

```
prop     ::= term propCont
propCont ::= '|' term propCont | ε
term     ::= factor termCont
termCont ::= '&' factor termCont | ε
factor   ::= '!' factor | name | constant | '(' prop ')'
constant ::= 'T' | 'F'
name     ::= 'a' | 'b' | ... | 'z'
```


## Compilar e executar

É necessário ter o [GHC e o cabal](https://www.haskell.org/ghcup/) instalados.

```bash
# compilar tudo
cabal build

# executar
cabal run -v0 calculadora < test/io/input1.txt

# testes automáticos (test/Spec.hs)
cabal test

# testes de entrada/saída (compara com test/io/output*.txt)
./run-tests.sh
```

## Exemplo

Entrada:

```
T
a&F
a
a|!a
!p&!!p
p&T|p
p|!p&q
p&!p&p
!(p&q)|p
```

Saída esperada:

```
TAUTOLOGY
CONTRADICTION
CONTINGENT
TAUTOLOGY
CONTRADICTION
CONTINGENT
CONTINGENT
CONTRADICTION
TAUTOLOGY
```


## Créditos

- Enunciado e código base: Pedro Vasconcelos e Jácome Cunha.
- Biblioteca de parsing baseada em *Programming in Haskell*, de Graham Hutton.
