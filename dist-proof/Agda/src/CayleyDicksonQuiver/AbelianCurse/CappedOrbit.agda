-- CayleyDicksonQuiver.AbelianCurse.CappedOrbit
--
-- The statement that CappedResidue.agda leaves unproved:
--
--   x ↦ a^x mod m  factors through the congruence _≈_ of Cap (n)  (M = n + 1)
--   exactly when  index ≤ M  and  period ∣ M.
--
-- It is proved here for the run of any deterministic system
--
--     q₀ given,   q_{k+1} = δ (q_k, a),
--
-- and then for the system  δ (q, b) = q · [b]  in Z/m, whose run is a^k mod m.
--
-- The index μ and the period π of a run are the two numbers that describe its
-- lasso: the run is periodic with period π from the index μ on, π is the
-- shortest period that the run ever has, and μ is as small as it can be for
-- that period. The theorem does not say that every run has an index and a
-- period. For a finite set of states this is the pigeonhole principle, which is
-- not formalised here.
--
-- Version notes. The file uses nothing of Data.Nat.DivMod except
-- %-distribˡ-*, in the last section. Division with remainder is replaced by
-- subtraction (divide-period), and _∣_ by Divides, so that the file does not
-- depend on the version of the standard library.
--
-- It needs CappedResidue.agda only for the names Cap.M, Cap._≈_ with its four
-- constructors ≈-refl, ≈-sym, ≈-trans and ≈-shift, Cap.cap, Cap.cap-inv and
-- Cap.cap-complete.
--
-- Checked with Agda 2.6.3 and agda-stdlib 1.7.3, with and without --safe
-- --without-K. The file has no postulate and no hole.

module CayleyDicksonQuiver.AbelianCurse.CappedOrbit where

open import Data.Nat
open import Data.Nat.DivMod using (_%_; %-distribˡ-*)
open import Data.Nat.Properties
open import Data.Product using (Σ; _,_; _×_)
open import Data.Sum using (_⊎_; inj₁; inj₂)
open import Data.Empty using (⊥; ⊥-elim)
open import Relation.Binary.PropositionalEquality
open import Relation.Nullary using (yes; no; ¬_)

open import CayleyDicksonQuiver.AbelianCurse.CappedResidue using (module Cap)

-- m divides k.  This is _∣_ of the standard library, written out.
Divides : ℕ → ℕ → Set
Divides m k = Σ ℕ (λ q → k ≡ q * m)

----------------------------------------------------------------------
-- Eventual periods of a sequence
----------------------------------------------------------------------

module Lasso {A : Set} (s : ℕ → A) where

  -- s has the period d from the index N on
  PeriodicFrom : ℕ → ℕ → Set
  PeriodicFrom N d = ∀ n → N ≤ n → s (n + d) ≡ s n

  weaken : ∀ {N N′ d} → N ≤ N′ → PeriodicFrom N d → PeriodicFrom N′ d
  weaken N≤N′ p n h = p n (≤-trans N≤N′ h)

  -- k periods at once
  periodic-many : ∀ {N d} → PeriodicFrom N d → ∀ k n → N ≤ n → s (n + k * d) ≡ s n
  periodic-many p zero    n h = cong s (+-identityʳ n)
  periodic-many {d = d} p (suc k) n h =
    trans (cong s (sym (+-assoc n d (k * d))))
          (trans (periodic-many p k (n + d) (≤-trans h (m≤m+n n d))) (p n h))

  -- Euclid by subtraction: a period d and a positive period π, both from the
  -- index N, give  d = r + q * π  with r < π, and r is a period from N as well.
  divide-period : ∀ {N π} → 0 < π → PeriodicFrom N π →
    ∀ fuel d → d ≤ fuel → PeriodicFrom N d →
    Σ ℕ (λ r → Σ ℕ (λ q → (d ≡ r + q * π) × (r < π) × PeriodicFrom N r))
  divide-period 0<π pπ zero zero z≤n pd = 0 , 0 , refl , 0<π , pd
  divide-period {N} {π} 0<π pπ (suc f) d d≤sf pd with d <? π
  ... | yes d<π = d , 0 , sym (+-identityʳ d) , d<π , pd
  ... | no  d≮π = step (divide-period 0<π pπ f d′ d′≤f pd′)
    where
    π≤d : π ≤ d
    π≤d = ≮⇒≥ d≮π

    d′ : ℕ
    d′ = d ∸ π

    e : π + d′ ≡ d
    e = m+[n∸m]≡n π≤d

    shape : ∀ n → (n + d′) + π ≡ n + d
    shape n = trans (+-assoc n d′ π) (cong (n +_) (trans (+-comm d′ π) e))

    -- d′ is a period from N: s (n + d′) = s ((n + d′) + π) = s (n + d) = s n
    pd′ : PeriodicFrom N d′
    pd′ n h = trans (sym (pπ (n + d′) (≤-trans h (m≤m+n n d′))))
                    (trans (cong s (shape n)) (pd n h))

    d′≤f : d′ ≤ f
    d′≤f = ≤-pred (≤-trans (subst (suc d′ ≤_) e (+-monoˡ-≤ d′ 0<π)) d≤sf)

    step : Σ ℕ (λ r → Σ ℕ (λ q → (d′ ≡ r + q * π) × (r < π) × PeriodicFrom N r)) →
           Σ ℕ (λ r → Σ ℕ (λ q → (d ≡ r + q * π) × (r < π) × PeriodicFrom N r))
    step (r , q , eq , r<π , pr) =
      r , suc q ,
      trans (sym e)
        (trans (cong (π +_) eq)
          (trans (sym (+-assoc π r (q * π)))
            (trans (cong (_+ q * π) (+-comm π r))
                   (+-assoc r π (q * π))))) ,
      r<π , pr

  -- index μ and period π of the sequence
  record IndexPeriod (μ π : ℕ) : Set where
    field
      π-pos    : 0 < π
      periodic : PeriodicFrom μ π
      -- no positive period, from any index, is shorter than π
      π-least  : ∀ {N d} → 0 < d → PeriodicFrom N d → π ≤ d
      -- μ is as small as it can be for the period π
      μ-least  : ∀ {μ′} → PeriodicFrom μ′ π → μ ≤ μ′

  -- every period of the sequence is a multiple of π
  period-divides : ∀ {μ π} → IndexPeriod μ π → ∀ {N d} → PeriodicFrom N d → Divides π d
  period-divides {μ} {π} ip {N} {d} pd =
    go (divide-period π-pos pπ d d ≤-refl pd′)
    where
    open IndexPeriod ip

    N₁ : ℕ
    N₁ = N ⊔ μ

    pπ : PeriodicFrom N₁ π
    pπ = weaken (≤-trans (m≤m⊔n μ N) (≤-reflexive (⊔-comm μ N))) periodic

    pd′ : PeriodicFrom N₁ d
    pd′ = weaken (m≤m⊔n N μ) pd

    go : Σ ℕ (λ r → Σ ℕ (λ q → (d ≡ r + q * π) × (r < π) × PeriodicFrom N₁ r)) → Divides π d
    go (zero  , q , eq , _   , _ ) = q , eq
    go (suc r , q , eq , r<π , pr) = ⊥-elim (<⇒≱ r<π (π-least (s≤s z≤n) pr))

----------------------------------------------------------------------
-- The criterion
----------------------------------------------------------------------

module Factorisation (n : ℕ) {A : Set} (s : ℕ → A) where
  open Cap n
  open Lasso s

  -- s respects the congruence generated by  x ~ x + M  (M ≤ x)
  Factors : Set
  Factors = ∀ {x y} → x ≈ y → s x ≡ s y

  -- M from the index on, and a multiple of the period: s respects _≈_
  index-period⇒factors : ∀ {μ π} → PeriodicFrom μ π → μ ≤ M → Divides π M → Factors
  index-period⇒factors {μ} {π} per μ≤M (q , Meq) = go
    where
    go : ∀ {x y} → x ≈ y → s x ≡ s y
    go ≈-refl          = refl
    go (≈-sym e)       = sym (go e)
    go (≈-trans e₁ e₂) = trans (go e₁) (go e₂)
    go (≈-shift {x} h) =
      sym (trans (cong s (cong (x +_) Meq))
                 (periodic-many per q x (≤-trans μ≤M h)))

  -- If s respects _≈_, then M is a period of s from the index M on.
  shift-periodic : Factors → PeriodicFrom M M
  shift-periodic F x h = sym (F (≈-shift h))

  -- ... and then the period π divides M
  factors⇒divides : ∀ {μ π} → IndexPeriod μ π → Factors → Divides π M
  factors⇒divides ip F = period-divides ip (shift-periodic F)

  -- If the index were larger than M, the last number of the pre-period,
  -- which is at least M, would be identified with a number of the cycle.
  too-short : ∀ {μ′ π} → M ≤ μ′ → IndexPeriod (suc μ′) π → Factors → ⊥
  too-short {μ′} {π} M≤μ′ ip F with factors⇒divides ip F
  ... | zero  , ()
  ... | suc k , Meq =
    1+n≰n (μ-least pμ′)
    where
    open IndexPeriod ip

    suc≤ : suc μ′ ≤ μ′ + π
    suc≤ = subst (suc μ′ ≤_) (+-comm π μ′) (+-monoˡ-≤ μ′ π-pos)

    -- s μ′ = s (μ′ + M) = s (μ′ + π)
    eq₁ : s μ′ ≡ s (μ′ + π)
    eq₁ = trans (F (≈-shift M≤μ′))
            (trans (cong s (trans (cong (μ′ +_) Meq) (sym (+-assoc μ′ π (k * π)))))
                   (periodic-many periodic k (μ′ + π) suc≤))

    pμ′ : PeriodicFrom μ′ π
    pμ′ m h with m≤n⇒m<n∨m≡n h
    ... | inj₁ μ′<m = periodic m μ′<m
    ... | inj₂ refl = sym eq₁

  factors⇒pre-period : ∀ {μ π} → IndexPeriod μ π → Factors → μ ≤ M
  factors⇒pre-period {zero}   ip F = z≤n
  factors⇒pre-period {suc μ′} ip F with M ≤? μ′
  ... | yes M≤μ′ = ⊥-elim (too-short M≤μ′ ip F)
  ... | no  M≰μ′ = ≰⇒> M≰μ′

  -- The criterion: with the index μ and the period π of s,
  --   s respects _≈_   ⇔   μ ≤ M  and  π divides M.
  criterion : ∀ {μ π} → IndexPeriod μ π →
    (Factors → (μ ≤ M × Divides π M)) × ((μ ≤ M × Divides π M) → Factors)
  criterion ip =
    (λ F → factors⇒pre-period ip F , factors⇒divides ip F) ,
    (λ { (μ≤M , dv) → index-period⇒factors (IndexPeriod.periodic ip) μ≤M dv })

  -- the same statement with the normal form instead of the congruence
  Factors-cap : Set
  Factors-cap = ∀ {x y} → cap x ≡ cap y → s x ≡ s y

  Factors⇔cap : (Factors → Factors-cap) × (Factors-cap → Factors)
  Factors⇔cap = (λ F e → F (cap-complete e)) , (λ G e → G (cap-inv e))

----------------------------------------------------------------------
-- The run of a deterministic system:  q_{k+1} = δ (q_k, a)
----------------------------------------------------------------------

module Orbit {Q Letter : Set} (δ : Q → Letter → Q) (a : Letter) (q₀ : Q) where

  run : ℕ → Q
  run zero    = q₀
  run (suc k) = δ (run k) a

  -- the criterion for this run
  module Criterion (n : ℕ) = Factorisation n run

----------------------------------------------------------------------
-- Powers modulo m = suc m′
----------------------------------------------------------------------

module PowerMod (m′ a : ℕ) where

  -- multiplication by [b] in Z/m
  δ : ℕ → ℕ → ℕ
  δ q b = (q * (b % suc m′)) % suc m′

  open Orbit δ a (1 % suc m′) public

  -- the run is  k ↦ a^k mod m
  run≡pow : ∀ k → run k ≡ (a ^ k) % suc m′
  run≡pow zero    = refl
  run≡pow (suc k) =
    trans (cong (λ t → (t * (a % suc m′)) % suc m′) (run≡pow k))
      (trans (sym (%-distribˡ-* (a ^ k) a (suc m′)))
             (cong (_% suc m′) (*-comm (a ^ k) a)))

----------------------------------------------------------------------
-- Transport along a pointwise equality of sequences
----------------------------------------------------------------------

module Transfer {A : Set} {s t : ℕ → A} (e : ∀ k → s k ≡ t k) where
  private
    module S = Lasso s
    module T = Lasso t

  periodic-transfer : ∀ {N d} → S.PeriodicFrom N d → T.PeriodicFrom N d
  periodic-transfer p n h = trans (sym (e (n + _))) (trans (p n h) (e n))

  periodic-transfer⁻¹ : ∀ {N d} → T.PeriodicFrom N d → S.PeriodicFrom N d
  periodic-transfer⁻¹ p n h = trans (e (n + _)) (trans (p n h) (sym (e n)))

  index-period-transfer : ∀ {μ π} → S.IndexPeriod μ π → T.IndexPeriod μ π
  index-period-transfer {μ} {π} ip = record
    { π-pos    = π-pos
    ; periodic = periodic-transfer periodic
    ; π-least  = λ 0<d p → π-least 0<d (periodic-transfer⁻¹ p)
    ; μ-least  = λ p → μ-least (periodic-transfer⁻¹ p)
    }
    where open S.IndexPeriod ip

  factors-transfer : ∀ n → Factorisation.Factors n s → Factorisation.Factors n t
  factors-transfer n F p = trans (sym (e _)) (trans (F p) (e _))

  factors-transfer⁻¹ : ∀ n → Factorisation.Factors n t → Factorisation.Factors n s
  factors-transfer⁻¹ n F p = trans (e _) (trans (F p) (sym (e _)))

----------------------------------------------------------------------
-- The statement of CappedResidue.agda, for  x ↦ a^x mod m
----------------------------------------------------------------------

module PowerModCriterion (m′ a : ℕ) where
  open PowerMod m′ a using (run; run≡pow)

  powmod : ℕ → ℕ
  powmod x = (a ^ x) % suc m′

  open Transfer {s = run} {t = powmod} run≡pow

  module L = Lasso powmod

  -- Let μ be the index and π the period of  x ↦ a^x mod m. Then
  --   x ↦ a^x mod m respects the congruence of Cap n  (M = n + 1)
  --   exactly when  μ ≤ M  and  π ∣ M.
  powmod-criterion : ∀ n {μ π} → L.IndexPeriod μ π →
    (Factorisation.Factors n powmod → (μ ≤ suc n × Divides π (suc n))) ×
    ((μ ≤ suc n × Divides π (suc n)) → Factorisation.Factors n powmod)
  powmod-criterion n ip = Factorisation.criterion n powmod ip
