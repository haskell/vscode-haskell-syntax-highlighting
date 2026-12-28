-- SYNTAX TEST "source.haskell" "Various tests for UnicodeSyntax variants"

{-# LANGUAGE Arrows, LinearTypes, OverloadedLabels, TemplateHaskell, UnicodeSyntax #-}


module UnicodeSyntax where

import Control.Arrow ( returnA )
import Language.Haskell.TH ( Exp, Q )

f1 ∷ ∀ (a ∷ ★). Show a ⇒ (a⊸a) → a ⊸ a
-- ^ keyword.operator.double-colon.haskell
--   ^ keyword.other.forall.haskell
--        ^ keyword.operator.double-colon.haskell
--          ^ storage.type.operator.infix.haskell
--            ^ keyword.operator.period.haskell
--                     ^ keyword.operator.big-arrow.haskell
--                         ^ keyword.operator.arrow.haskell
--                             ^ keyword.operator.arrow.haskell
--                                 ^ keyword.operator.arrow.haskell
f1 g x = g x

data T1 a where
  MkT1 ∷ a ⊸ (a ⊸ a) → T1 a
--     ^ keyword.operator.double-colon.haskell
--         ^ keyword.operator.arrow.haskell
--              ^ keyword.operator.arrow.haskell
--                   ^ keyword.operator.arrow.haskell
  MkT2 ∷ { fld1 ∷ a ⊸ a } → T1 a
--     ^ keyword.operator.double-colon.haskell
--              ^ keyword.operator.double-colon.haskell
--                  ^ keyword.operator.arrow.haskell
--                        ^ keyword.operator.arrow.haskell

data R1 a b = R1 { fld2 ∷ a ⊸ b, fld3 ∷ a → b }
--                      ^ keyword.operator.double-colon.haskell
--                          ^ keyword.operator.arrow.haskell
--                                    ^ keyword.operator.double-colon.haskell
--                                        ^ keyword.operator.arrow.haskell

type S1 a = a ⊸ ()
--            ^ keyword.operator.arrow.haskell

class C1 a where { op1 ∷ a ⊸ a }
--                     ^ keyword.operator.double-colon.haskell
--                         ^ keyword.operator.arrow.haskell

foreign import ccall "sin" f2 ∷ Double → Double
--                            ^ keyword.operator.double-colon.haskell
--                                     ^ keyword.operator.arrow.haskell

-- Not an arrow when part of a longer operator.
type a ⊸+ b = (a, b)
--     ^^ storage.type.operator.infix.haskell
--     ^^ - keyword.operator.arrow.haskell

f3 ∷ a ⊸+ b → a
--     ^^ storage.type.operator.infix.haskell
--     ^^ - keyword.operator.arrow.haskell
--          ^ keyword.operator.arrow.haskell
f3 (x, _) = x

g1 ∷ (Int → Int) → Int → Int
g1 h = proc x → do
--            ^ keyword.operator.arrow.haskell
  y ← h ⤙ x
--  ^ keyword.operator.arrow.left.haskell
--      ^ keyword.operator.arrow.left.tail.haskell
  h ⤛ y
--  ^ keyword.operator.arrow.left.tail.double.haskell
  x ⤚ h
--  ^ keyword.operator.arrow.tail.haskell
  y ⤜ h
--  ^ keyword.operator.arrow.tail.double.haskell

-- '↢' has no special meaning
(↢) ∷ a → b → a
x1 ↢ _ = x1
-- ^ keyword.operator.infix.haskell
-- ^ - keyword.operator.arrow.left.tail.haskell

-- '←' ends a type annotation.
g2 ∷ Int → Int
g2 = proc x → do { y ∷ Int ← negate ⤙ x; returnA ⤙ y }
--                     ^^^ storage.type.haskell
--                         ^ keyword.operator.arrow.left.haskell
--                           ^^^^^^ - variable.other.generic-type.haskell
--                                  ^ keyword.operator.arrow.left.tail.haskell
--                                               ^ keyword.operator.arrow.left.tail.haskell

-- 'λ' is a letter, not a variant of '\'
g3 ∷ Int
g3 = (const ∷ λ → b → λ) 1 True
--            ^ variable.other.generic-type.haskell
--              ^ keyword.operator.arrow.haskell
--                ^ variable.other.generic-type.haskell
--                  ^ keyword.operator.arrow.haskell
--                    ^ variable.other.generic-type.haskell


both ∷ ((e, s) → Int) → ((e, s) → Int) → (e, s) → Int
both h1 h2 e = h1 e + h2 e

-- Arrow notation brackets
g4 ∷ Int → Int
g4 = proc x → ⦇both (negate ⤙ x) (returnA ⤙ x)⦈
--            ^ punctuation.paren.haskell
--                          ^ keyword.operator.arrow.left.tail.haskell
--                                        ^ keyword.operator.arrow.left.tail.haskell
--                                            ^ punctuation.paren.haskell

-- Quotations
q1, q2, q3, q4 ∷ Q Exp
q1 = ⟦1⟧
--   ^ keyword.operator.quasi-quotation.begin.haskell
--    ^ constant.numeric.integral.decimal.haskell
--     ^ keyword.operator.quasi-quotation.end.haskell

q2 = const ⟦\x → $q1 + x⟧ True
--         ^^^^^^^^^^^^^^ meta.quasi-quotation.haskell
--         ^ keyword.operator.quasi-quotation.begin.haskell
--          ^ keyword.operator.lambda.haskell
--             ^ keyword.operator.arrow.haskell
--               ^ keyword.operator.prefix.dollar.haskell
--                      ^ keyword.operator.quasi-quotation.end.haskell
--                        ^^^^ - meta.quasi-quotation.haskell

q3 = ⟦#lbl⟧
--    ^ keyword.operator.prefix.hash.haskell
--     ^^^ entity.name.label.haskell

q4 = const ⟦1 ∷ Int⟧ True
--              ^^^ storage.type.haskell
--                 ^ keyword.operator.quasi-quotation.end.haskell
--                   ^^^^ - meta.quasi-quotation.haskell

q5 ∷ Int
q5 = negate $⟦1⟧
--          ^ keyword.operator.prefix.dollar.haskell
--           ^ keyword.operator.quasi-quotation.begin.haskell

-- '=' ends a type annotation, even when directly followed by a bracket.
q6 ∷ Q Exp =⟦1⟧
--          ^ keyword.operator.quasi-quotation.begin.haskell
