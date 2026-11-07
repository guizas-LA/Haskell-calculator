-- | Tabela de verdade e classificação

module Evaluator (Subst, vars, allVars, bools, substs, eval, truthTable,
                  classify) where

import Data.List (nub)
import Syntax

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
