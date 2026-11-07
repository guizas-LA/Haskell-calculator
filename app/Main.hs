-- | Calculadora lógica 
-- Lê proposições da entrada padrão, uma por linha e escreve TAUTOLOGY, CONTRADICTION ou CONTINGENT para cada uma.
module Main where

import Parser
import Evaluator

main :: IO ()
main = do txt <- getContents
          calculator (lines txt)

-- | ciclo de leitura: trata uma linha de cada vez;
-- as linhas vazias (ou só com espaços) são ignoradas
calculator :: [String] -> IO ()
calculator [] = return ()
calculator (l:ls)
  | semEspacos l == "" = calculator ls
  | otherwise          = do putStrLn (evaluate l)
                            calculator ls

-- | classifica uma única linha
evaluate :: String -> String
evaluate line = case parseProp line of
                  Just p  -> classify p
                  Nothing -> "parse error"
