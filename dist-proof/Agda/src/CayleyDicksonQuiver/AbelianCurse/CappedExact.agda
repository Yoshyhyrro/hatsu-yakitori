-- CayleyDicksonQuiver.AbelianCurse.CappedExact
--
-- Capped numbers with an index that says whether the size is exact.
--
-- A capped number y stands for a true number x. Two things can be known:
--
--   exact   cap x ≡ y.            Size and residue of x are both known.
--   approx  x ≡ y + k * M.        Only the residue of x is known: x is y plus
--                                 whole multiples of M, but y need not be
--                                 below or above M in the way that x is.
--
-- The generating step of the congruence ≈ of CappedResidue.agda is
-- "x ≈ x + M, provided that M ≤ x". The index drops exactly this guard: an
-- approximation is reachable from y by shifts of M, whatever the size of y.
-- When y < M, x may be much larger than y. When M ≤ y, the guard holds, and
-- cap y is exact again (approx-promote).
--
-- Why this matters for towers a^^b mod m. The cap trick reduces the exponent
-- modulo phi(m), with the guard phi(m). The residue of a^x mod m survives (that
-- is CappedOrbit.agda), but the size of a^x relative to m can be lost: the
-- size of a^t reaches m at a threshold T = T(a, m), which can be larger than
-- phi(m). Then the result is only approx. For a = 2 and m = 6, T = 3 and
-- phi(6) = 2, and 2^^3 = 16 gets the value 4 instead of cap 16 = 10.
-- power-exact gives the condition under which the result stays exact, and it
-- can be checked from a and m alone, before anything is computed.
--
-- Version notes. The file uses only names that exist in the standard library
-- in both the 1.7 and the 2.x series, apart from Data.Nat.Solver. It needs
-- CappedResidue.agda for Cap.M, Cap._≈_, Cap.cap, Cap.cap-small, Cap.cap-big,
-- Cap.cap-sound, Cap.cap-inv, Cap.cap-add, Cap.cap-mul and Cap.shift-many, and
-- CappedOrbit.agda for Divides, Lasso and Factorisation.
--
-- Checked with Agda 2.6.3 and agda-stdlib 1.7.3, with and without --safe
-- --without-K. The file has no postulate and no hole.

module CayleyDicksonQuiver.AbelianCurse.CappedExact where

open import Data.Nat
open import Data.Nat.DivMod using (_%_)
open import Data.Nat.Properties
open import Data.Nat.Solver using (module +-*-Solver)
open import Data.Product using (Σ; _,_; _×_)
open import Data.Empty using (⊥)
open import Relation.Binary.PropositionalEquality
open import Relation.Nullary using (¬_)

open import CayleyDicksonQuiver.AbelianCurse.CappedResidue using (module Cap)
open import CayleyDicksonQuiver.AbelianCurse.CappedOrbit using (Divides; module Lasso; module Factorisation)

open +-*-Solver using (solve; _:+_; _:*_; _:=_)

----------------------------------------------------------------------
-- The index
----------------------------------------------------------------------

data Exactness : Set where
  exact  : Exactness
  approx : Exactness

-- a result is exact only if all of its inputs are exact
_∧ₑ_ : Exactness → Exactness → Exactness
exact ∧ₑ exact = exact
exact ∧ₑ approx = approx
approx ∧ₑ _     = approx

----------------------------------------------------------------------
-- What a capped number stands for
----------------------------------------------------------------------

module Rep (n : ℕ) where
  open Cap n

  -- Represents e x y: the capped number y stands for the true number x
  Represents : Exactness → ℕ → ℕ → Set
  Represents exact  x y = cap x ≡ y
  Represents approx x y = Σ ℕ (λ k → x ≡ y + k * M)

  -- Not to be confused with Cap.Capped of CappedResidue.agda, the set of the fixed
  -- points of cap: Represented e x is a number y together with a proof that y
  -- stands for the true number x.
  Represented : Exactness → ℕ → Set
  Represented e x = Σ ℕ (Represents e x)

  -- Once the guard holds, the size is known again.
  approx-promote : ∀ {x y} → M ≤ y → Represents approx x y → Represents exact x (cap y)
  approx-promote {x} {y} M≤y (k , eq) =
    trans (cong cap eq) (sym (cap-inv (shift-many k M≤y)))

  -- A small number is exact if it was not shifted.
  small-exact : ∀ {y} → y < M → Represents exact y y
  small-exact y<M = cap-small y<M

  -- Sums and products of exact numbers are exact (cap-add, cap-mul).
  exact-add : ∀ {x x′ y y′} → Represents exact x y → Represents exact x′ y′ →
              Represents exact (x + x′) (cap (y + y′))
  exact-add {x} {x′} {y} {y′} ex ex′ =
    trans (cap-add x x′) (cong cap (cong₂ _+_ ex ex′))

  exact-mul : ∀ {x x′ y y′} → Represents exact x y → Represents exact x′ y′ →
              Represents exact (x * x′) (cap (y * y′))
  exact-mul {x} {x′} {y} {y′} ex ex′ =
    trans (cap-mul x x′) (cong cap (cong₂ _*_ ex ex′))

  -- Sums and products of approximations are approximations.
  approx-add : ∀ {x x′ y y′} → Represents approx x y → Represents approx x′ y′ →
               Represents approx (x + x′) (y + y′)
  approx-add {x} {x′} {y} {y′} (k , e₁) (k′ , e₂) =
    (k + k′) ,
    trans (cong₂ _+_ e₁ e₂)
      (solve 5 (λ y k y′ k′ M → (y :+ k :* M) :+ (y′ :+ k′ :* M) := (y :+ y′) :+ (k :+ k′) :* M)
               refl y k y′ k′ M)

  approx-mul : ∀ {x x′ y y′} → Represents approx x y → Represents approx x′ y′ →
               Represents approx (x * x′) (y * y′)
  approx-mul {x} {x′} {y} {y′} (k , e₁) (k′ , e₂) =
    (y * k′ + k * y′ + k * k′ * M) ,
    trans (cong₂ _*_ e₁ e₂)
      (solve 5 (λ y k y′ k′ M → (y :+ k :* M) :* (y′ :+ k′ :* M)
                               := y :* y′ :+ (y :* k′ :+ k :* y′ :+ k :* k′ :* M) :* M)
               refl y k y′ k′ M)

----------------------------------------------------------------------
-- What a consumer can do with them
----------------------------------------------------------------------

-- Let s be periodic from the index μ with the period π, and let π divide M.
module Transport (n : ℕ) {A : Set} (s : ℕ → A) where
  open Cap n
  open Lasso s
  open Factorisation n s using (Factors)

  -- An exact number needs no lower bound: s x = s (cap x).
  exact-transport : Factors → ∀ {x y} → cap x ≡ y → s x ≡ s y
  exact-transport F {x} refl = F (cap-sound x)

  -- An approximation needs the consumer's index: μ ≤ y.
  approx-transport : ∀ {μ π} → PeriodicFrom μ π → Divides π M →
                     ∀ {x y} → μ ≤ y → (Σ ℕ (λ k → x ≡ y + k * M)) → s x ≡ s y
  approx-transport {μ} {π} per (q , Meq) {x} {y} μ≤y (k , eq) =
    trans (cong s (trans eq (cong (y +_) kM)))
          (periodic-many per (k * q) y μ≤y)
    where
    kM : k * M ≡ (k * q) * π
    kM = trans (cong (k *_) Meq) (sym (*-assoc k q π))

----------------------------------------------------------------------
-- Towers: when does the cap of a power stay exact?
----------------------------------------------------------------------

-- Base a, result modulus m = suc m′.
module PowerExact (m′ a : ℕ) where
  module Res = Cap m′

  -- the residue of a^x, and the capped value of a^x
  r : ℕ → ℕ
  r x = (a ^ x) % suc m′

  c : ℕ → ℕ
  c x = Res.cap (a ^ x)

  module _ (μ π T : ℕ)
           (per : Lasso.PeriodicFrom r μ π)                  -- the residue is periodic from μ
           (big : ∀ x → T ≤ x → suc m′ ≤ a ^ x)              -- the size of a^x is at least m from T
           where

    -- From max μ T on, the capped value is periodic as well: it is r x + m.
    c-periodic : Lasso.PeriodicFrom c (μ ⊔ T) π
    c-periodic x h =
      trans (Res.cap-big (big (x + π) (≤-trans T≤x (m≤m+n x π))))
        (trans (cong (_+ suc m′) (per x μ≤x))
               (sym (Res.cap-big (big x T≤x))))
      where
      μ≤x : μ ≤ x
      μ≤x = ≤-trans (m≤m⊔n μ T) h

      T≤x : T ≤ x
      T≤x = ≤-trans (≤-trans (m≤m⊔n T μ) (≤-reflexive (⊔-comm T μ))) h

    -- The exactness criterion. Let M = suc n be a multiple of the period, and at
    -- least as large as the index μ and as the size threshold T. Then the exact
    -- capped value of a^x depends on the exponent x only through ≈ of Cap n.
    power-exact : ∀ n → μ ⊔ T ≤ suc n → Divides π (suc n) → Factorisation.Factors n c
    power-exact n le dv = Factorisation.index-period⇒factors n c c-periodic le dv

----------------------------------------------------------------------
-- The case a = 2, m = 6: M = phi(6) = 2 is too small
----------------------------------------------------------------------

module Example where
  open PowerExact 5 2 using (r; c)

  -- The residue is the same for 4 and 2 ...
  residue-agrees : r 4 ≡ r 2
  residue-agrees = refl

  -- ... and 4 and 2 are identified by the congruence of Cap 1 (M = 2) ...
  4≈2 : Cap._≈_ 1 4 2
  4≈2 = Cap.cap-complete 1 refl

  -- ... but the capped values differ: cap 16 = 10 and cap 4 = 4. The size of
  -- 2^x relative to 6 is not known from the exponent modulo phi(6) = 2.
  capped-differs : ¬ (c 4 ≡ c 2)
  capped-differs ()

  not-exact : ¬ (Factorisation.Factors 1 c)
  not-exact F = capped-differs (F 4≈2)

----------------------------------------------------------------------
-- The guard is needed: without M ≤ y, the size is lost
----------------------------------------------------------------------

module GuardNeeded where
  open Rep 2                -- M = 3
  open Cap 2 using (cap)

  -- 4 = 1 + 1 * 3 is an approximation of 1 ... but cap 4 = 4, and cap 1 = 1.
  promote-needs-guard : ¬ (∀ {x y} → Represents approx x y → Represents exact x (cap y))
  promote-needs-guard H = absurd (H {4} {1} (1 , refl))
    where
    absurd : ¬ (cap 4 ≡ cap 1)
    absurd ()
