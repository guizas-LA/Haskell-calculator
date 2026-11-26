-- | Testes automáticos 
module Main where

import System.Exit (exitFailure)
import Syntax
import Parser
import Evaluator

-- | compara o valor obtido com o esperado; devolve True se forem iguais
check :: (Eq a, Show a) => String -> a -> a -> IO Bool
check nome obtido esperado
  | obtido == esperado = return True
  | otherwise = do
      putStrLn ("FALHOU: " ++ nome)
      putStrLn ("  esperado: " ++ show esperado)
      putStrLn ("  obtido:   " ++ show obtido)
      return False

----------------------------------------------------------------
-- 1. Parser

-- | (entrada, árvore esperada)
parserCasos :: [(String, Maybe Prop)]
parserCasos =
  -- tabela do enunciado
  [ ("a&b",     Just (And (Var 'a') (Var 'b')))
  , ("a&b&c",   Just (And (And (Var 'a') (Var 'b')) (Var 'c')))
  , ("a&b|c",   Just (Or (And (Var 'a') (Var 'b')) (Var 'c')))
  , ("a&(b|c)", Just (And (Var 'a') (Or (Var 'b') (Var 'c'))))
  , ("!a|a",    Just (Or (Not (Var 'a')) (Var 'a')))
  , ("T&!b",    Just (And (Const True) (Not (Var 'b'))))
  -- mais casos
  , ("a|b|c",   Just (Or (Or (Var 'a') (Var 'b')) (Var 'c')))
  , ("!!p",     Just (Not (Not (Var 'p'))))
  , ("!(a|b)",  Just (Not (Or (Var 'a') (Var 'b'))))
  , ("!a&b",    Just (And (Not (Var 'a')) (Var 'b')))
  , ("F",       Just (Const False))
  , (" a & b\r", Just (And (Var 'a') (Var 'b')))
  -- inválidos
  , ("",     Nothing)
  , ("a&",   Nothing)
  , ("&a",   Nothing)
  , ("(a",   Nothing)
  , ("a)",   Nothing)
  , ("ab",   Nothing)
  , ("A",    Nothing)
  , ("TT",   Nothing)
  , ("a||b", Nothing)
  , ("1",    Nothing)
  ]

testesParser :: [IO Bool]
testesParser = [check ("parse " ++ show s) (parseProp s) e | (s, e) <- parserCasos]

----------------------------------------------------------------
-- 2. Classificação

-- | faz parse e classifica uma linha
classifyLine :: String -> String
classifyLine s = case parseProp s of
                   Just p  -> classify p
                   Nothing -> "parse error"

-- | (entrada, classificação esperada)
classifyCasos :: [(String, String)]
classifyCasos =
  -- exemplo do enunciado (input1.txt)
  [ ("T",        "TAUTOLOGY")
  , ("a&F",      "CONTRADICTION")
  , ("a",        "CONTINGENT")
  , ("a|!a",     "TAUTOLOGY")
  , ("!p&!!p",   "CONTRADICTION")
  , ("p&T|p",    "CONTINGENT")
  , ("p|!p&q",   "CONTINGENT")
  , ("p&!p&p",   "CONTRADICTION")
  , ("!(p&q)|p", "TAUTOLOGY")
  -- casos extra do plano
  , ("F",            "CONTRADICTION")
  , ("F&T",          "CONTRADICTION")
  , ("!T",           "CONTRADICTION")
  , ("!F",           "TAUTOLOGY")
  , ("T|F",          "TAUTOLOGY")
  , ("T&F",          "CONTRADICTION")
  , ("!!!p",         "CONTINGENT")
  , ("p&!p",         "CONTRADICTION")
  , ("p|q",          "CONTINGENT")
  , ("(p|q)&!p&!q",  "CONTRADICTION")
  , ("p|q&!q",       "CONTINGENT")
  , ("(p|q)&!q",     "CONTINGENT")
  , ("!(p&q)|p&q",   "TAUTOLOGY")
  , ("!(p|q)|p|q",   "TAUTOLOGY")
  , ("(p&q)|(!p&!q)|(p&!q)|(!p&q)", "TAUTOLOGY")
  , ("a&b&c&d&e&f&g&h",             "CONTINGENT")
  , ("a|!a|b&c&d&e&f&g&h&i&j&k",    "TAUTOLOGY")
  , ("((((p))))",    "CONTINGENT")
  , ("p&(q|!q)",     "CONTINGENT")
  , ("p|(q&!q)|!p",  "TAUTOLOGY")
  , ("x&y|!x|!y",    "TAUTOLOGY")
  , ("a&",           "parse error")
  ]

testesClassify :: [IO Bool]
testesClassify = [check ("classify " ++ show s) (classifyLine s) e | (s, e) <- classifyCasos]

----------------------------------------------------------------
-- 3. Funções auxiliares (proposições sem variáveis)

testesAux :: [IO Bool]
testesAux =
  [ check "bools 0"        (bools 0) [[]]
  , check "bools 2"        (bools 2) [[False,False],[False,True],[True,False],[True,True]]
  , check "vars sem repetidos" (vars (And (Var 'p') (Or (Var 'q') (Var 'p')))) "pq"
  , check "truthTable T"   (truthTable (Const True)) [True]
  , check "truthTable F&T" (truthTable (And (Const False) (Const True))) [False]
  ]

----------------------------------------------------------------

main :: IO ()
main = do
  resultados <- sequence (testesParser ++ testesClassify ++ testesAux)
  let falhas = length (filter not resultados)
  putStrLn (show (length resultados - falhas) ++ "/" ++ show (length resultados) ++ " testes passaram")
  if falhas > 0 then exitFailure else return ()
