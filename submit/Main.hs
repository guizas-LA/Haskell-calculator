{-# OPTIONS_GHC -Wno-unused-do-bind #-}
module Main where

import Parsing
import Data.Char (isLower, isSpace)
import Data.List (nub)

----------------------------------------------------------------
-- Syntax
-- | Tipo de dados das proposições lógicas

data Prop = Const Bool        -- constantes (T / F)
          | Var Char          -- variáveis
          | And Prop Prop     -- conjunção
          | Or Prop Prop      -- disjunção
          | Not Prop          -- negação
          deriving (Show, Eq)

----------------------------------------------------------------
-- Parser 
-- | Parser de proposições



-- | disjunções: uma ou mais conjunções separadas por '|'
prop :: Parser Prop
prop = do t <- term
          propCont t

-- | o acumulador acc guarda o que já foi lido à esquerda,
propCont :: Prop -> Parser Prop
propCont acc = do char '|'
                  t <- term
                  propCont (Or acc t)
               <|> return acc

-- | conjunções: um ou mais fatores separados por '&'
term :: Parser Prop
term = do f <- factor
          termCont f

-- | igual ao propCont: a&b&c fica And (And a b) c
termCont :: Prop -> Parser Prop
termCont acc = do char '&'
                  f <- factor
                  termCont (And acc f)
               <|> return acc

-- | o '!' aplica-se só a um fator, por isso !a&b fica And (Not a) b
factor :: Parser Prop
factor = do char '!'
            f <- factor
            return (Not f)
         <|>
         name
         <|>
         constant
         <|>
         do char '('
            p <- prop
            char ')'
            return p

-- | constantes T e F
constant :: Parser Prop
constant = do char 'T'
              return (Const True)
           <|>
           do char 'F'
              return (Const False)

-- | variáveis: uma única letra minúscula
name :: Parser Prop
name = do c <- satisfy isLower
          return (Var c)

-- | tira os espaços, tabs e '\r' de uma linha
semEspacos :: String -> String
semEspacos txt = [c | c <- txt, not (isSpace c)]

-- | faz parse de uma linha inteira e só aceita se o parser consumir a linha toda
parseProp :: String -> Maybe Prop
parseProp txt = case parse prop (semEspacos txt) of
                  [ (p, "") ] -> Just p
                  _ -> Nothing

----------------------------------------------------------------
-- Evaluator 
-- | Tabela de verdade e classificação



-- | uma substituição diz o valor de cada variável 
type Subst = [(Char, Bool)]

-- | todas as variáveis que aparecem na proposição, sem repetições
vars :: Prop -> [Char]
vars p = nub (allVars p)

-- | todas as variáveis, com repetições
allVars :: Prop -> [Char]
allVars (Const _) = []
allVars (Var x)   = [x]
allVars (Not p)   = allVars p
allVars (And p q) = allVars p ++ allVars q
allVars (Or p q)  = allVars p ++ allVars q

-- | todas as combinações de n booleanos 
bools :: Int -> [[Bool]]
bools 0 = [[]]
bools n = [b : bs | b <- [False, True], bs <- bools (n-1)]

-- | todas as substituições possíveis para as variáveis de p
substs :: Prop -> [Subst]
substs p = [zip (vars p) bs | bs <- bools (length (vars p))]

-- | valor de verdade de p para uma substituição s
eval :: Subst -> Prop -> Bool
eval _ (Const b) = b
eval s (Var x)   = case lookup x s of
                     Just b  -> b
                     Nothing -> False   
eval s (Not p)   = not (eval s p)
eval s (And p q) = eval s p && eval s q
eval s (Or p q)  = eval s p || eval s q

-- | a última coluna da tabela de verdade
truthTable :: Prop -> [Bool]
truthTable p = [eval s p | s <- substs p]

-- | classifica a proposição a partir da tabela de verdade
classify :: Prop -> String
classify p
  | and (truthTable p)       = "TAUTOLOGY"
  | not (or (truthTable p))  = "CONTRADICTION"
  | otherwise                = "CONTINGENT"

----------------------------------------------------------------
-- main
-- | Calculadora lógica 
-- Lê proposições da entrada padrão, uma por linha e escreve TAUTOLOGY, CONTRADICTION ou CONTINGENT para cada uma.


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
