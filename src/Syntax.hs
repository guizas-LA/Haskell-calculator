-- | Tipo de dados das proposições lógicas
module Syntax (Prop(..)) where

data Prop = Const Bool        -- constantes (T / F)
          | Var Char          -- variáveis
          | And Prop Prop     -- conjunção
          | Or Prop Prop      -- disjunção
          | Not Prop          -- negação
          deriving (Show, Eq)
