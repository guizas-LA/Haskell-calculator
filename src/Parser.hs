-- | Parser de proposições
-- Segue o mesmo padrão do parser de expressões do Calculator.hs:
--   expr  passa a  prop  e  '+'  passa a  '|'
--   term  continua  term  e  '*'  passa a  '&'
--
-- Gramática:
--
-- prop     ::= term propCont
-- propCont ::= '|' term propCont | epsilon
--
-- term     ::= factor termCont
-- termCont ::= '&' factor termCont | epsilon
--
-- factor   ::= '!' factor | name | constant | '(' prop ')'
-- constant ::= 'T' | 'F'
-- name     ::= 'a' | 'b' | ... | 'z'
module Parser (prop, propCont, term, termCont, factor, constant, name,
               semEspacos, parseProp) where

import Parsing
import Data.Char
import Syntax

-- | disjunções: uma ou mais conjunções separadas por '|'
prop :: Parser Prop
prop = do t <- term
          propCont t

-- | o acumulador acc guarda o que já foi lido à esquerda,
-- por isso a|b|c fica Or (Or a b) c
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
