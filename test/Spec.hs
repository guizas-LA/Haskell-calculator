module Main where

import System.Exit (exitFailure)

-- | Compara o valor obtido com o esperado; devolve True se forem iguais.
check :: (Eq a, Show a) => String -> a -> a -> IO Bool
check nome obtido esperado
  | obtido == esperado = return True
  | otherwise = do
      putStrLn ("FALHOU: " ++ nome)
      putStrLn ("  esperado: " ++ show esperado)
      putStrLn ("  obtido:   " ++ show obtido)
      return False

-- Passo 5: acrescentar aqui os testes do parser e do classify.
tests :: [IO Bool]
tests =
  [ check "sanidade" (1 + 1 :: Int) 2
  ]

main :: IO ()
main = do
  resultados <- sequence tests
  let falhas = length (filter not resultados)
  putStrLn (show (length resultados - falhas) ++ "/" ++ show (length resultados) ++ " testes passaram")
  if falhas > 0 then exitFailure else return ()
