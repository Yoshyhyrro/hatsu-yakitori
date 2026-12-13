{-# OPTIONS --safe #-}

-- CayleyDicksonQuiver.AbelianCurse.CapAff
--
-- Prototype for Irundykue-syry Discussion #7.  The affine maps x -> a*x + b
-- over capped numbers form a finite, non-commutative monoid and therefore a
-- target for `AssociatorRelation.Eval`.
module CayleyDicksonQuiver.AbelianCurse.CapAff where

open import CayleyDicksonQuiver
  using (Pair; Vertex; Arrow; mkArrow; decreases; Path; empty-path; extend-path;
         AssociatorType; type-A; type-B)
open import CayleyDicksonQuiver.AssociatorRelation
  using (Mon; module Eval; module TypeWord; PathEquivT; assoc-code;
         assoc-code-injective)
open import CayleyDicksonQuiver.AbelianCurse.CappedResidue using (module Cap)
open import Data.Empty using (⊥-elim)
open import Data.Fin using (toℕ)
open import Data.Fin.Properties using (toℕ<n; toℕ-injective)
open import Data.List using (List; []; _∷_; length)
open import Data.Nat
open import Data.Nat.DivMod using (_%_; [m+kn]%n≡m%n; m<n⇒m%n≡m)
open import Data.Nat.Properties
  using (≤-refl; ≤-trans; <-≤-trans; ≤-<-trans; <⇒≱; ≮⇒≥; m≤n+m; n≤1+n;
         +-comm; +-assoc; +-identityʳ; +-monoʳ-<; +-cancelʳ-≡;
         *-comm; *-assoc; *-identityˡ; *-zeroʳ; *-suc; *-distribˡ-+;
         *-monoʳ-≤; *-cancelˡ-≡; ^-monoʳ-≤; ^-monoʳ-<; m^n>0)
open import Data.Product using (_×_; _,_; proj₁; proj₂)
open import Relation.Binary.PropositionalEquality
open import Relation.Nullary using (¬_)

code : AssociatorType → ℕ
code t = toℕ (assoc-code t)

------------------------------------------------------------------------
-- 1. The monoid, for every modulus M = suc n
------------------------------------------------------------------------

module Affine (n : ℕ) where
  open Cap n

  Elem : Set
  Elem = Capped × Capped

  infixr 7 _·_

  _·_ : Elem → Elem → Elem
  ((a₁ , _) , (b₁ , _)) · ((a₂ , _) , (b₂ , _)) =
    (cap (a₁ * a₂) , cap-idem (a₁ * a₂)) ,
    (cap (a₁ * b₂ + b₁) , cap-idem (a₁ * b₂ + b₁))

  nought : Capped
  nought = 0 , cap-small (s≤s z≤n)

  e : Elem
  e = one , nought

  ·-assoc : ∀ x y z → (x · y) · z ≡ x · (y · z)
  ·-assoc (a₁@(u₁ , _) , (v₁ , _)) (a₂@(u₂ , _) , (v₂ , _)) (a₃@(u₃ , _) , (v₃ , _)) =
    cong₂ _,_ (⊗-assoc a₁ a₂ a₃) (Capped-≡ second)
    where
    ring : (u₁ * u₂) * v₃ + (u₁ * v₂ + v₁) ≡ u₁ * (u₂ * v₃ + v₂) + v₁
    ring =
      trans (cong (_+ (u₁ * v₂ + v₁)) (*-assoc u₁ u₂ v₃))
        (trans (sym (+-assoc (u₁ * (u₂ * v₃)) (u₁ * v₂) v₁))
               (cong (_+ v₁) (sym (*-distribˡ-+ u₁ (u₂ * v₃) v₂))))

    second : cap (cap (u₁ * u₂) * v₃ + cap (u₁ * v₂ + v₁))
           ≡ cap (u₁ * cap (u₂ * v₃ + v₂) + v₁)
    second =
      trans (cap-inv (+-cong (*-cong (≈-sym (cap-sound (u₁ * u₂))) (≈-refl {v₃}))
                             (≈-sym (cap-sound (u₁ * v₂ + v₁)))))
        (trans (cong cap ring)
               (cap-inv (+-cong (*-cong (≈-refl {u₁}) (cap-sound (u₂ * v₃ + v₂))) (≈-refl {v₁}))))

  ·-idˡ : ∀ x → e · x ≡ x
  ·-idˡ (a , (v , p)) = cong₂ _,_ (⊗-idˡ a) (Capped-≡ second)
    where
    second : cap (cap 1 * v + 0) ≡ v
    second =
      trans (cap-inv (+-cong (*-cong (≈-sym (cap-sound 1)) (≈-refl {v})) (≈-refl {0})))
        (trans (cong cap (trans (+-identityʳ (1 * v)) (*-identityˡ v))) p)

  ·-idʳ : ∀ x → x · e ≡ x
  ·-idʳ (a@(u , _) , (v , p)) = cong₂ _,_ (⊗-idʳ a) (Capped-≡ second)
    where
    second : cap (u * 0 + v) ≡ v
    second = trans (cong (λ z → cap (z + v)) (*-zeroʳ u)) p

  CapAff : Mon
  CapAff = record
    { M = Elem ; _∙_ = _·_ ; ε = e
    ; ∙-assoc = ·-assoc ; ∙-idˡ = ·-idˡ ; ∙-idʳ = ·-idʳ }

  ----------------------------------------------------------------------
  -- 2. Generators, and compatibility with PathEquivT
  ----------------------------------------------------------------------

  gen : AssociatorType → Elem
  gen t = (cap 4 , cap-idem 4) , (cap (code t) , cap-idem (code t))

  eval-word : List AssociatorType → Elem
  eval-word []      = e
  eval-word (t ∷ w) = gen t · eval-word w

  module Typed (t : Pair → AssociatorType) where
    open Eval CapAff (λ p → gen (t p))
    open TypeWord t using (type-word)

    respects-affine : Respects t
    respects-affine _ _ same = cong gen same

    invariant : ∀ {v1 v2} {p q : Path v1 v2} → PathEquivT t p q → ev p ≡ ev q
    invariant = respects⇒ev respects-affine

    ev-is-eval-word : ∀ {v1 v2} (p : Path v1 v2) → ev p ≡ eval-word (type-word p)
    ev-is-eval-word empty-path        = refl
    ev-is-eval-word (extend-path a p) =
      cong (gen (t (Arrow.zero-div a)) ·_) (ev-is-eval-word p)

  ----------------------------------------------------------------------
  -- 3. A word evaluates to the capped radix-4 encoding
  ----------------------------------------------------------------------

  size : List AssociatorType → ℕ
  size w = 4 ^ length w

  digits : List AssociatorType → ℕ
  digits []      = 0
  digits (t ∷ w) = 4 * digits w + code t

  first second : List AssociatorType → ℕ
  first  w = proj₁ (proj₁ (eval-word w))
  second w = proj₁ (proj₂ (eval-word w))

  first-spec : ∀ w → first w ≡ cap (size w)
  first-spec []      = refl
  first-spec (t ∷ w) =
    trans (cong (λ z → cap (cap 4 * z)) (first-spec w)) (sym (cap-mul 4 (size w)))

  second-spec : ∀ w → second w ≡ cap (digits w)
  second-spec []      = sym (cap-small (s≤s z≤n))
  second-spec (t ∷ w) =
    trans (cong (λ z → cap (cap 4 * z + cap (code t))) (second-spec w))
          (cap-inv (+-cong (*-cong (≈-sym (cap-sound 4)) (≈-sym (cap-sound (digits w))))
                           (≈-sym (cap-sound (code t)))))

------------------------------------------------------------------------
-- 4. Facts about the encoding that do not depend on the modulus
------------------------------------------------------------------------

size′ : List AssociatorType → ℕ
size′ w = 4 ^ length w

digits′ : List AssociatorType → ℕ
digits′ []      = 0
digits′ (t ∷ w) = 4 * digits′ w + code t

code<4 : ∀ t → code t < 4
code<4 t = toℕ<n (assoc-code t)

code-injective : ∀ {s t} → code s ≡ code t → s ≡ t
code-injective same = assoc-code-injective (toℕ-injective same)

digits<size : ∀ w → digits′ w < size′ w
digits<size []      = s≤s z≤n
digits<size (t ∷ w) =
  <-≤-trans (+-monoʳ-< (4 * digits′ w) (code<4 t))
            (subst (_≤ 4 * size′ w)
                   (trans (*-suc 4 (digits′ w)) (+-comm 4 (4 * digits′ w)))
                   (*-monoʳ-≤ 4 (digits<size w)))

last-digit : ∀ q c → c < 4 → (4 * q + c) % 4 ≡ c
last-digit q c c<4 =
  trans (cong (_% 4) (trans (+-comm (4 * q) c) (cong (c +_) (*-comm 4 q))))
        (trans ([m+kn]%n≡m%n c q 4) (m<n⇒m%n≡m c<4))

split-digit : ∀ q r {c d} → c < 4 → d < 4 → 4 * q + c ≡ 4 * r + d → q ≡ r × c ≡ d
split-digit q r {c} {d} c<4 d<4 same = quotient , remainder
  where
  remainder : c ≡ d
  remainder =
    trans (sym (last-digit q c c<4))
          (trans (cong (_% 4) same) (last-digit r d d<4))

  quotient : q ≡ r
  quotient =
    *-cancelˡ-≡ q r 4
      (+-cancelʳ-≡ c (4 * q) (4 * r) (trans same (cong (4 * r +_) (sym remainder))))

4≤size-cons : ∀ w → 2 ≤ 4 * size′ w
4≤size-cons w =
  ≤-trans (s≤s (s≤s z≤n)) (*-monoʳ-≤ 4 (m^n>0 4 (length w)))

decode : ∀ v w → size′ v ≡ size′ w → digits′ v ≡ digits′ w → v ≡ w
decode [] [] _ _ = refl
decode [] (t ∷ w) same _ =
  ⊥-elim (<⇒≱ (4≤size-cons w) (subst (_≤ 1) same ≤-refl))
decode (s ∷ v) [] same _ =
  ⊥-elim (<⇒≱ (4≤size-cons v) (subst (_≤ 1) (sym same) ≤-refl))
decode (s ∷ v) (t ∷ w) same-size same-digits
  with split-digit (digits′ v) (digits′ w) (code<4 s) (code<4 t) same-digits
... | tails , heads =
  cong₂ _∷_ (code-injective heads)
            (decode v w (*-cancelˡ-≡ (size′ v) (size′ w) 4 same-size) tails)

------------------------------------------------------------------------
-- 5. Modulus M = 4^L + 1: injective up to length L, overflow detected
------------------------------------------------------------------------

module Bounded (L : ℕ) where
  open Affine (4 ^ L)
  open Cap (4 ^ L) using (cap; cap-small; cap-big)

  modulus : ℕ
  modulus = suc (4 ^ L)

  private
    size<M : ∀ w → length w ≤ L → size′ w < modulus
    size<M w short = s≤s (^-monoʳ-≤ 4 short)

    first-exact : ∀ w → length w ≤ L → first w ≡ size′ w
    first-exact w short = trans (first-spec w) (cap-small (size<M w short))

    digits-agree : ∀ w → digits w ≡ digits′ w
    digits-agree []      = refl
    digits-agree (t ∷ w) = cong (λ z → 4 * z + code t) (digits-agree w)

    second-exact : ∀ w → length w ≤ L → second w ≡ digits′ w
    second-exact w short =
      trans (second-spec w)
        (trans (cong cap (digits-agree w))
               (cap-small (≤-trans (digits<size w) (≤-trans (n≤1+n _) (size<M w short)))))

  separates : ∀ v w → length v ≤ L → length w ≤ L → eval-word v ≡ eval-word w → v ≡ w
  separates v w short-v short-w same =
    decode v w
      (trans (sym (first-exact v short-v))
             (trans (cong (λ x → proj₁ (proj₁ x)) same) (first-exact w short-w)))
      (trans (sym (second-exact v short-v))
             (trans (cong (λ x → proj₁ (proj₂ x)) same) (second-exact w short-w)))

  -- the size bit of the first component is clear for every short word ...
  short-is-clear : ∀ w → length w ≤ L → first w < modulus
  short-is-clear w short = subst (_< modulus) (sym (first-exact w short)) (size<M w short)

  -- ... and set for every longer word
  long-is-set : ∀ w → L < length w → modulus ≤ first w
  long-is-set w long =
    subst (modulus ≤_)
          (sym (trans (first-spec w) (cap-big (^-monoʳ-< 4 (s≤s (s≤s z≤n)) long))))
          (m≤n+m modulus (size′ w % modulus))

------------------------------------------------------------------------
-- 6. Two examples
------------------------------------------------------------------------

-- the order of the arrows is kept (M = 17)
order-matters : let open Affine 16 in gen type-A · gen type-B ≢ gen type-B · gen type-A
order-matters same with cong (λ x → proj₁ (proj₂ x)) same
... | ()

-- with M = 4^L (here L = 2) two different words give the same element
collision : let open Affine 15 in
  eval-word (type-A ∷ type-A ∷ []) ≡ eval-word (type-A ∷ type-A ∷ type-A ∷ [])
collision = cong₂ _,_ (Cap.Capped-≡ 15 refl) (Cap.Capped-≡ 15 refl)

------------------------------------------------------------------------
-- 7. Paths are short: the kernel dimension strictly decreases
------------------------------------------------------------------------

length-bound : ∀ (t : Pair → AssociatorType) {v1 v2} (p : Path v1 v2) →
  length (TypeWord.type-word t p) + Vertex.kernel-dim v2 ≤ Vertex.kernel-dim v1
length-bound t empty-path = ≤-refl
length-bound t (extend-path (mkArrow _ (decreases smaller _)) p) =
  ≤-trans (s≤s (length-bound t p)) smaller
