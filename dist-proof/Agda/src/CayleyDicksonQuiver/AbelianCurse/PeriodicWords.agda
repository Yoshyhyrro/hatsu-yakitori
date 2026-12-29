-- CayleyDicksonQuiver.AbelianCurse.PeriodicWords
--
-- Periodic words u^k under a derivation, p-adically.  The general statements
-- behind `TruncatedCurvatureTorsion` (the symmetry factor of x³ and x²) and
-- `FrobeniusDefect` (the defect ∂_4 - ∂_2² on letters), for every k, every
-- prime p, every ring and every derivation.
--
-- Part A, the symmetry factor.  For a derivation D of a ring and a trace τ
-- (additive, with τ (a b) = τ (b a); the projection to the quotient by
-- commutators is the example), for every u and every k ≥ 1:
--
--     τ (D (u^k)) = k · τ (D u · u^(k-1))                     (`trace-power`)
--
-- `TruncatedCurvatureTorsion.d2-xxx` is the case u = x, k = 3, D = ∂_2, and
-- `d3-xx` the case u = x, k = 2, D = ∂_3, in the quotient by brackets.
--
-- Part B, p-adically.  Write c = τ (D u · u^(k-1)).
--
--   * tame, p ∤ k: if a k = 1 + b p, then a · τ (D (u^k)) = c + p · (b · c)
--     (`tame`).  Modulo p the class c is a multiple of τ (D (u^k)): a
--     periodic input whose period is prime to p creates no new class at p.
--   * wild, k = p^e k₀: τ (D (u^k)) = p^e · (k₀ · c) (`wild`): the image of a
--     periodic input is divisible by p^e.  So it is only through stabilizers
--     of order divisible by p that p-torsion can enter, as the computations
--     recorded in the note (AC11) show for the curvature lattices.
--
-- Part C, the Frobenius defect for p = 2 on all words.  For two derivations
-- D, D′, if D′ a = D (D a) + 2 y_a on letters a, then the same holds, with an
-- explicit witness, on every product of letters (`even-word`) and every sum
-- (`even-⊕`).  The witness at a b is y_a b + a y_b - D a · D b.  With
-- D = ∂_2, D′ = ∂_4 in ℤ⟨x,y⟩ and `FrobeniusDefect.defect-even-x`,
-- `defect-even-y` on the letters, this says that the defect
-- δ = (∂_4 - ∂_2²) / 2 is integral on the whole free algebra.  That
-- instantiation is not formalized: `NCPoly` is not packaged here as a ring
-- whose equality is the equality of polynomials.
--
-- The ring and the monoid are records with exactly the laws used, over
-- propositional equality, so that the file does not depend on the version
-- of the standard library's algebra hierarchy.
--
-- Part D: an instance with a nonzero derivation, so that the hypotheses are
-- not vacuous: the dual numbers ℤ[ε]/(ε²) with D (a + b ε) = b ε and the
-- identity as trace; for u = 1 + ε, D (u³) = 3 ε = 3 · D u · u² (`check-*`).
--
-- Not proved: Part C for odd p (it needs the binomial theorem for D^p and
-- p | C(p, i)); any instantiation in the free algebra; the residual 2-torsion
-- at degrees 10 and 11 of the note.
--
-- Type-checked under Agda 2.6.3 / standard-library 2.1.1 only.
module CayleyDicksonQuiver.AbelianCurse.PeriodicWords where

open import Data.List using (List; []; _∷_)
open import Data.Nat using (ℕ; zero; suc; _+_; _*_; _^_)
import Data.Nat.Properties as ℕP
open import Data.Product using (Σ; _,_; _×_)
open import Relation.Binary.PropositionalEquality
  using (_≡_; refl; sym; trans; cong; cong₂; module ≡-Reasoning)
open ≡-Reasoning

------------------------------------------------------------------------
-- The structures used
------------------------------------------------------------------------

record Ring′ : Set₁ where
  infixl 6 _⊕_
  infixl 7 _⊗_
  infix  8 ⊝_
  field
    R        : Set
    _⊕_ _⊗_  : R → R → R
    ⊝_       : R → R
    𝟘 𝟙      : R
    ⊕-assoc  : ∀ a b c → (a ⊕ b) ⊕ c ≡ a ⊕ (b ⊕ c)
    ⊕-comm   : ∀ a b → a ⊕ b ≡ b ⊕ a
    ⊕-idˡ    : ∀ a → 𝟘 ⊕ a ≡ a
    ⊝-invˡ   : ∀ a → ⊝ a ⊕ a ≡ 𝟘
    ⊗-assoc  : ∀ a b c → (a ⊗ b) ⊗ c ≡ a ⊗ (b ⊗ c)
    ⊗-idˡ    : ∀ a → 𝟙 ⊗ a ≡ a
    ⊗-idʳ    : ∀ a → a ⊗ 𝟙 ≡ a
    distribˡ : ∀ a b c → a ⊗ (b ⊕ c) ≡ a ⊗ b ⊕ a ⊗ c
    distribʳ : ∀ a b c → (b ⊕ c) ⊗ a ≡ b ⊗ a ⊕ c ⊗ a

-- The target of a trace: a commutative monoid.
record CMon : Set₁ where
  infixl 6 _⊞_
  field
    G       : Set
    _⊞_     : G → G → G
    ε       : G
    ⊞-assoc : ∀ a b c → (a ⊞ b) ⊞ c ≡ a ⊞ (b ⊞ c)
    ⊞-comm  : ∀ a b → a ⊞ b ≡ b ⊞ a
    ⊞-idˡ   : ∀ a → ε ⊞ a ≡ a

module Multiples (M : CMon) where
  open CMon M

  -- n · g
  times : ℕ → G → G
  times zero    g = ε
  times (suc n) g = g ⊞ times n g

  ⊞-idʳ : ∀ a → a ⊞ ε ≡ a
  ⊞-idʳ a = trans (⊞-comm a ε) (⊞-idˡ a)

  times-+ : ∀ m n g → times (m + n) g ≡ times m g ⊞ times n g
  times-+ zero    n g = sym (⊞-idˡ (times n g))
  times-+ (suc m) n g =
    trans (cong (g ⊞_) (times-+ m n g)) (sym (⊞-assoc g (times m g) (times n g)))

  times-* : ∀ m n g → times (m * n) g ≡ times m (times n g)
  times-* zero    n g = refl
  times-* (suc m) n g = trans (times-+ n (m * n) g) (cong (times n g ⊞_) (times-* m n g))

------------------------------------------------------------------------
-- Part A and Part B: the symmetry factor, and its p-adic reading
------------------------------------------------------------------------

module SymmetryFactor (RR : Ring′) (M : CMon) where
  open Ring′ RR
  open CMon M
  open Multiples M

  pow : R → ℕ → R
  pow u zero    = 𝟙
  pow u (suc n) = u ⊗ pow u n

  pow-suc-right : ∀ u n → pow u n ⊗ u ≡ pow u (suc n)
  pow-suc-right u zero    = trans (⊗-idˡ u) (sym (⊗-idʳ u))
  pow-suc-right u (suc n) = trans (⊗-assoc u (pow u n) u) (cong (u ⊗_) (pow-suc-right u n))

  pow-+ : ∀ u m n → pow u m ⊗ pow u n ≡ pow u (m + n)
  pow-+ u zero    n = ⊗-idˡ (pow u n)
  pow-+ u (suc m) n = trans (⊗-assoc u (pow u m) (pow u n)) (cong (u ⊗_) (pow-+ u m n))

  module _ (D     : R → R)
           (D-⊗   : ∀ a b → D (a ⊗ b) ≡ D a ⊗ b ⊕ a ⊗ D b)
           (τ     : R → G)
           (τ-⊕   : ∀ a b → τ (a ⊕ b) ≡ τ a ⊞ τ b)
           (τ-cyc : ∀ a b → τ (a ⊗ b) ≡ τ (b ⊗ a)) where

    -- τ (D (u^(k+1)) · u^m) = (k+1) · τ (D u · u^(k+m))
    claim : ∀ u k m → τ (D (pow u (suc k)) ⊗ pow u m) ≡ times (suc k) (τ (D u ⊗ pow u (k + m)))
    claim u zero m =
      begin
        τ (D (u ⊗ 𝟙) ⊗ pow u m) ≡⟨ cong (λ t → τ (D t ⊗ pow u m)) (⊗-idʳ u) ⟩
        τ (D u ⊗ pow u m)       ≡⟨ sym (⊞-idʳ _) ⟩
        τ (D u ⊗ pow u m) ⊞ ε   ∎
    claim u (suc k) m =
      begin
        τ (D (u ⊗ pow u (suc k)) ⊗ pow u m)
          ≡⟨ cong (λ t → τ (t ⊗ pow u m)) (D-⊗ u (pow u (suc k))) ⟩
        τ ((D u ⊗ pow u (suc k) ⊕ u ⊗ D (pow u (suc k))) ⊗ pow u m)
          ≡⟨ cong τ (distribʳ (pow u m) _ _) ⟩
        τ (D u ⊗ pow u (suc k) ⊗ pow u m ⊕ u ⊗ D (pow u (suc k)) ⊗ pow u m)
          ≡⟨ τ-⊕ _ _ ⟩
        τ (D u ⊗ pow u (suc k) ⊗ pow u m) ⊞ τ (u ⊗ D (pow u (suc k)) ⊗ pow u m)
          ≡⟨ cong₂ _⊞_ first second ⟩
        T ⊞ times (suc k) T
      ∎
      where
      T : G
      T = τ (D u ⊗ pow u (suc k + m))

      first : τ (D u ⊗ pow u (suc k) ⊗ pow u m) ≡ T
      first = cong τ (trans (⊗-assoc (D u) (pow u (suc k)) (pow u m))
                            (cong (D u ⊗_) (pow-+ u (suc k) m)))

      second : τ (u ⊗ D (pow u (suc k)) ⊗ pow u m) ≡ times (suc k) T
      second =
        begin
          τ (u ⊗ D (pow u (suc k)) ⊗ pow u m)   ≡⟨ cong τ (⊗-assoc u _ _) ⟩
          τ (u ⊗ (D (pow u (suc k)) ⊗ pow u m)) ≡⟨ τ-cyc u _ ⟩
          τ ((D (pow u (suc k)) ⊗ pow u m) ⊗ u) ≡⟨ cong τ (⊗-assoc _ _ _) ⟩
          τ (D (pow u (suc k)) ⊗ (pow u m ⊗ u))
            ≡⟨ cong (λ t → τ (D (pow u (suc k)) ⊗ t)) (pow-suc-right u m) ⟩
          τ (D (pow u (suc k)) ⊗ pow u (suc m)) ≡⟨ claim u k (suc m) ⟩
          times (suc k) (τ (D u ⊗ pow u (k + suc m)))
            ≡⟨ cong (λ e → times (suc k) (τ (D u ⊗ pow u e))) (ℕP.+-suc k m) ⟩
          times (suc k) T ∎

    -- Part A: τ (D (u^(k+1))) = (k+1) · τ (D u · u^k)
    trace-power : ∀ u k → τ (D (pow u (suc k))) ≡ times (suc k) (τ (D u ⊗ pow u k))
    trace-power u k =
      trans (cong τ (sym (⊗-idʳ (D (pow u (suc k))))))
     (trans (claim u k zero)
            (cong (λ e → times (suc k) (τ (D u ⊗ pow u e))) (ℕP.+-identityʳ k)))

    -- Part B, tame: if a (k+1) = 1 + b p, the class c is a (k+1)-th part of
    -- τ (D (u^(k+1))) up to a multiple of p.
    tame : ∀ u k p a b → a * suc k ≡ suc (b * p) →
      times a (τ (D (pow u (suc k))))
        ≡ τ (D u ⊗ pow u k) ⊞ times p (times b (τ (D u ⊗ pow u k)))
    tame u k p a b e =
      trans (cong (times a) (trace-power u k))
     (trans (sym (times-* a (suc k) c))
     (trans (cong (λ n → times n c) e)
            (cong (c ⊞_) (trans (cong (λ n → times n c) (ℕP.*-comm b p)) (times-* p b c)))))
      where
      c : G
      c = τ (D u ⊗ pow u k)

    -- Part B, wild: if k + 1 = p^e k₀, τ (D (u^(k+1))) is p^e times something.
    wild : ∀ u k p e k₀ → suc k ≡ p ^ e * k₀ →
      τ (D (pow u (suc k))) ≡ times (p ^ e) (times k₀ (τ (D u ⊗ pow u k)))
    wild u k p e k₀ h =
      trans (trace-power u k)
     (trans (cong (λ n → times n (τ (D u ⊗ pow u k))) h) (times-* (p ^ e) k₀ _))

------------------------------------------------------------------------
-- Part C: the Frobenius defect for p = 2, from letters to all words
------------------------------------------------------------------------

module FrobeniusTwo (RR : Ring′) where
  open Ring′ RR

  ⊕-idʳ : ∀ a → a ⊕ 𝟘 ≡ a
  ⊕-idʳ a = trans (⊕-comm a 𝟘) (⊕-idˡ a)

  ⊝-invʳ : ∀ a → a ⊕ ⊝ a ≡ 𝟘
  ⊝-invʳ a = trans (⊕-comm a (⊝ a)) (⊝-invˡ a)

  interchange : ∀ a b c d → (a ⊕ b) ⊕ (c ⊕ d) ≡ (a ⊕ c) ⊕ (b ⊕ d)
  interchange a b c d =
    begin
      (a ⊕ b) ⊕ (c ⊕ d) ≡⟨ ⊕-assoc a b (c ⊕ d) ⟩
      a ⊕ (b ⊕ (c ⊕ d)) ≡⟨ cong (a ⊕_) (sym (⊕-assoc b c d)) ⟩
      a ⊕ ((b ⊕ c) ⊕ d) ≡⟨ cong (λ t → a ⊕ (t ⊕ d)) (⊕-comm b c) ⟩
      a ⊕ ((c ⊕ b) ⊕ d) ≡⟨ cong (a ⊕_) (⊕-assoc c b d) ⟩
      a ⊕ (c ⊕ (b ⊕ d)) ≡⟨ sym (⊕-assoc a c (b ⊕ d)) ⟩
      (a ⊕ c) ⊕ (b ⊕ d) ∎

  left-swap : ∀ a b c → a ⊕ (b ⊕ c) ≡ b ⊕ (a ⊕ c)
  left-swap a b c =
    trans (sym (⊕-assoc a b c)) (trans (cong (_⊕ c) (⊕-comm a b)) (⊕-assoc b a c))

  cancel-double : ∀ s w → (w ⊕ w) ⊕ ((s ⊕ ⊝ w) ⊕ (s ⊕ ⊝ w)) ≡ s ⊕ s
  cancel-double s w =
    begin
      (w ⊕ w) ⊕ ((s ⊕ ⊝ w) ⊕ (s ⊕ ⊝ w)) ≡⟨ cong ((w ⊕ w) ⊕_) (interchange s (⊝ w) s (⊝ w)) ⟩
      (w ⊕ w) ⊕ ((s ⊕ s) ⊕ (⊝ w ⊕ ⊝ w)) ≡⟨ left-swap (w ⊕ w) (s ⊕ s) _ ⟩
      (s ⊕ s) ⊕ ((w ⊕ w) ⊕ (⊝ w ⊕ ⊝ w)) ≡⟨ cong ((s ⊕ s) ⊕_) (interchange w w (⊝ w) (⊝ w)) ⟩
      (s ⊕ s) ⊕ ((w ⊕ ⊝ w) ⊕ (w ⊕ ⊝ w)) ≡⟨ cong (λ t → (s ⊕ s) ⊕ (t ⊕ t)) (⊝-invʳ w) ⟩
      (s ⊕ s) ⊕ (𝟘 ⊕ 𝟘)                 ≡⟨ cong ((s ⊕ s) ⊕_) (⊕-idˡ 𝟘) ⟩
      (s ⊕ s) ⊕ 𝟘                        ≡⟨ ⊕-idʳ (s ⊕ s) ⟩
      s ⊕ s ∎

  module _ (D D′  : R → R)
           (D-⊕   : ∀ a b → D (a ⊕ b) ≡ D a ⊕ D b)
           (D-⊗   : ∀ a b → D (a ⊗ b) ≡ D a ⊗ b ⊕ a ⊗ D b)
           (D′-⊕  : ∀ a b → D′ (a ⊕ b) ≡ D′ a ⊕ D′ b)
           (D′-⊗  : ∀ a b → D′ (a ⊗ b) ≡ D′ a ⊗ b ⊕ a ⊗ D′ b) where

    -- D′ a = D (D a) + 2 y for some y: the defect D′ - D² is even at a.
    EvenDefect : R → Set
    EvenDefect a = Σ R (λ y → D′ a ≡ D (D a) ⊕ (y ⊕ y))

    -- D² is a derivation up to the even term 2 (D a · D b).
    D²-⊗ : ∀ a b → D (D (a ⊗ b)) ≡ (D (D a) ⊗ b ⊕ a ⊗ D (D b)) ⊕ (D a ⊗ D b ⊕ D a ⊗ D b)
    D²-⊗ a b =
      begin
        D (D (a ⊗ b))             ≡⟨ cong D (D-⊗ a b) ⟩
        D (D a ⊗ b ⊕ a ⊗ D b)     ≡⟨ D-⊕ _ _ ⟩
        D (D a ⊗ b) ⊕ D (a ⊗ D b) ≡⟨ cong₂ _⊕_ (D-⊗ (D a) b) (D-⊗ a (D b)) ⟩
        (D (D a) ⊗ b ⊕ D a ⊗ D b) ⊕ (D a ⊗ D b ⊕ a ⊗ D (D b))
          ≡⟨ cong ((D (D a) ⊗ b ⊕ D a ⊗ D b) ⊕_) (⊕-comm _ _) ⟩
        (D (D a) ⊗ b ⊕ D a ⊗ D b) ⊕ (a ⊗ D (D b) ⊕ D a ⊗ D b)
          ≡⟨ interchange _ _ _ _ ⟩
        (D (D a) ⊗ b ⊕ a ⊗ D (D b)) ⊕ (D a ⊗ D b ⊕ D a ⊗ D b) ∎

    even-⊗ : ∀ {a b} → EvenDefect a → EvenDefect b → EvenDefect (a ⊗ b)
    even-⊗ {a} {b} (y , ea) (y′ , eb) = z , proof
      where
      w Q s z : R
      w = D a ⊗ D b
      Q = D (D a) ⊗ b ⊕ a ⊗ D (D b)
      s = y ⊗ b ⊕ a ⊗ y′
      z = s ⊕ ⊝ w

      proof : D′ (a ⊗ b) ≡ D (D (a ⊗ b)) ⊕ (z ⊕ z)
      proof =
        begin
          D′ (a ⊗ b)          ≡⟨ D′-⊗ a b ⟩
          D′ a ⊗ b ⊕ a ⊗ D′ b ≡⟨ cong₂ (λ p q → p ⊗ b ⊕ a ⊗ q) ea eb ⟩
          (D (D a) ⊕ (y ⊕ y)) ⊗ b ⊕ a ⊗ (D (D b) ⊕ (y′ ⊕ y′))
            ≡⟨ cong₂ _⊕_ (distribʳ b _ _) (distribˡ a _ _) ⟩
          (D (D a) ⊗ b ⊕ (y ⊕ y) ⊗ b) ⊕ (a ⊗ D (D b) ⊕ a ⊗ (y′ ⊕ y′))
            ≡⟨ interchange _ _ _ _ ⟩
          Q ⊕ ((y ⊕ y) ⊗ b ⊕ a ⊗ (y′ ⊕ y′))
            ≡⟨ cong (Q ⊕_) (trans (cong₂ _⊕_ (distribʳ b y y) (distribˡ a y′ y′))
                                  (interchange _ _ _ _)) ⟩
          Q ⊕ (s ⊕ s)
            ≡⟨ cong (Q ⊕_) (sym (cancel-double s w)) ⟩
          Q ⊕ ((w ⊕ w) ⊕ (z ⊕ z))
            ≡⟨ sym (⊕-assoc Q (w ⊕ w) (z ⊕ z)) ⟩
          (Q ⊕ (w ⊕ w)) ⊕ (z ⊕ z)
            ≡⟨ cong (_⊕ (z ⊕ z)) (sym (D²-⊗ a b)) ⟩
          D (D (a ⊗ b)) ⊕ (z ⊕ z) ∎

    even-⊕ : ∀ {a b} → EvenDefect a → EvenDefect b → EvenDefect (a ⊕ b)
    even-⊕ {a} {b} (y , ea) (y′ , eb) = (y ⊕ y′) ,
      (begin
        D′ (a ⊕ b)  ≡⟨ D′-⊕ a b ⟩
        D′ a ⊕ D′ b ≡⟨ cong₂ _⊕_ ea eb ⟩
        (D (D a) ⊕ (y ⊕ y)) ⊕ (D (D b) ⊕ (y′ ⊕ y′)) ≡⟨ interchange _ _ _ _ ⟩
        (D (D a) ⊕ D (D b)) ⊕ ((y ⊕ y) ⊕ (y′ ⊕ y′))
          ≡⟨ cong₂ _⊕_ (sym (trans (cong D (D-⊕ a b)) (D-⊕ (D a) (D b))))
                       (interchange y y y′ y′) ⟩
        D (D (a ⊕ b)) ⊕ ((y ⊕ y′) ⊕ (y ⊕ y′)) ∎)

    -- Words: nonempty products of letters.
    prod⁺ : R → List R → R
    prod⁺ g []       = g
    prod⁺ g (h ∷ hs) = g ⊗ prod⁺ h hs

    data AllEven : List R → Set where
      []  : AllEven []
      _∷_ : ∀ {h hs} → EvenDefect h → AllEven hs → AllEven (h ∷ hs)

    -- If the defect is even on the letters, it is even on every word.
    even-word : ∀ {g hs} → EvenDefect g → AllEven hs → EvenDefect (prod⁺ g hs)
    even-word eg []         = eg
    even-word eg (eh ∷ ehs) = even-⊗ eg (even-word eh ehs)

------------------------------------------------------------------------
-- Part D: an instance, the dual numbers ℤ[ε]/(ε²) with D (a + b ε) = b ε
------------------------------------------------------------------------

module DualNumbers where
  open import Data.Integer as ℤ using (ℤ) renaming (+_ to pos)
  open import Data.Integer.Solver using (module +-*-Solver)
  open +-*-Solver using (solve; _:=_; _:+_; _:*_; :-_; con)

  Dual : Set
  Dual = ℤ × ℤ

  infixl 6 _⊕d_
  infixl 7 _⊗d_

  _⊕d_ _⊗d_ : Dual → Dual → Dual
  (a , b) ⊕d (c , d) = (a ℤ.+ c) , (b ℤ.+ d)
  (a , b) ⊗d (c , d) = (a ℤ.* c) , ((a ℤ.* d) ℤ.+ (b ℤ.* c))

  ⊝d : Dual → Dual
  ⊝d (a , b) = ℤ.- a , ℤ.- b

  pair≡ : ∀ {a b c d : ℤ} → a ≡ c → b ≡ d → (a , b) ≡ (c , d)
  pair≡ refl refl = refl

  zero-d one-d : Dual
  zero-d = pos 0 , pos 0
  one-d  = pos 1 , pos 0

  add-assoc : ∀ a c e → (a ℤ.+ c) ℤ.+ e ≡ a ℤ.+ (c ℤ.+ e)
  add-assoc = solve 3 (λ a c e → (a :+ c) :+ e := a :+ (c :+ e)) refl
  add-comm : ∀ a c → a ℤ.+ c ≡ c ℤ.+ a
  add-comm = solve 2 (λ a c → a :+ c := c :+ a) refl
  add-idˡ : ∀ a → pos 0 ℤ.+ a ≡ a
  add-idˡ = solve 1 (λ a → con (pos 0) :+ a := a) refl
  neg-invˡ : ∀ a → (ℤ.- a) ℤ.+ a ≡ pos 0
  neg-invˡ = solve 1 (λ a → (:- a) :+ a := con (pos 0)) refl

  dual : Ring′
  dual = record
    { R = Dual ; _⊕_ = _⊕d_ ; _⊗_ = _⊗d_ ; ⊝_ = ⊝d ; 𝟘 = zero-d ; 𝟙 = one-d
    ; ⊕-assoc = λ { (a , b) (c , d) (e , f) → pair≡ (add-assoc a c e) (add-assoc b d f) }
    ; ⊕-comm  = λ { (a , b) (c , d) → pair≡ (add-comm a c) (add-comm b d) }
    ; ⊕-idˡ   = λ { (a , b) → pair≡ (add-idˡ a) (add-idˡ b) }
    ; ⊝-invˡ  = λ { (a , b) → pair≡ (neg-invˡ a) (neg-invˡ b) }
    ; ⊗-assoc = λ { (a , b) (c , d) (e , f) → pair≡
        (solve 3 (λ a c e → (a :* c) :* e := a :* (c :* e)) refl a c e)
        (solve 6 (λ a b c d e f → ((a :* c) :* f) :+ (((a :* d) :+ (b :* c)) :* e)
                                  := (a :* ((c :* f) :+ (d :* e))) :+ (b :* (c :* e))) refl a b c d e f) }
    ; ⊗-idˡ   = λ { (a , b) → pair≡
        (solve 1 (λ a → con (pos 1) :* a := a) refl a)
        (solve 2 (λ a b → (con (pos 1) :* b) :+ (con (pos 0) :* a) := b) refl a b) }
    ; ⊗-idʳ   = λ { (a , b) → pair≡
        (solve 1 (λ a → a :* con (pos 1) := a) refl a)
        (solve 2 (λ a b → (a :* con (pos 0)) :+ (b :* con (pos 1)) := b) refl a b) }
    ; distribˡ = λ { (a , b) (c , d) (e , f) → pair≡
        (solve 3 (λ a c e → a :* (c :+ e) := (a :* c) :+ (a :* e)) refl a c e)
        (solve 6 (λ a b c d e f → (a :* (d :+ f)) :+ (b :* (c :+ e))
                                  := ((a :* d) :+ (b :* c)) :+ ((a :* f) :+ (b :* e))) refl a b c d e f) }
    ; distribʳ = λ { (a , b) (c , d) (e , f) → pair≡
        (solve 3 (λ a c e → (c :+ e) :* a := (c :* a) :+ (e :* a)) refl a c e)
        (solve 6 (λ a b c d e f → ((c :+ e) :* b) :+ ((d :+ f) :* a)
                                  := ((c :* b) :+ (d :* a)) :+ ((e :* b) :+ (f :* a))) refl a b c d e f) }
    }

  dualAdd : CMon
  dualAdd = record
    { G = Dual ; _⊞_ = _⊕d_ ; ε = zero-d
    ; ⊞-assoc = λ { (a , b) (c , d) (e , f) → pair≡ (add-assoc a c e) (add-assoc b d f) }
    ; ⊞-comm  = λ { (a , b) (c , d) → pair≡ (add-comm a c) (add-comm b d) }
    ; ⊞-idˡ   = λ { (a , b) → pair≡ (add-idˡ a) (add-idˡ b) }
    }

  -- the derivation and the trace
  Dε : Dual → Dual
  Dε (a , b) = pos 0 , b

  Dε-⊗ : ∀ x y → Dε (x ⊗d y) ≡ Dε x ⊗d y ⊕d x ⊗d Dε y
  Dε-⊗ (a , b) (c , d) = pair≡
    (solve 2 (λ a c → con (pos 0) := (con (pos 0) :* c) :+ (a :* con (pos 0))) refl a c)
    (solve 4 (λ a b c d → (a :* d) :+ (b :* c)
                          := ((con (pos 0) :* d) :+ (b :* c)) :+ ((a :* d) :+ (b :* con (pos 0)))) refl a b c d)

  τ-id : Dual → Dual
  τ-id x = x

  ⊗d-comm : ∀ x y → τ-id (x ⊗d y) ≡ τ-id (y ⊗d x)
  ⊗d-comm (a , b) (c , d) = pair≡
    (solve 2 (λ a c → a :* c := c :* a) refl a c)
    (solve 4 (λ a b c d → (a :* d) :+ (b :* c) := (c :* b) :+ (d :* a)) refl a b c d)

  open SymmetryFactor dual dualAdd using (pow; trace-power)
  open Multiples dualAdd using (times)

  dual-trace-power : ∀ u k → Dε (pow u (suc k)) ≡ times (suc k) (Dε u ⊗d pow u k)
  dual-trace-power = trace-power Dε Dε-⊗ τ-id (λ _ _ → refl) ⊗d-comm

  -- u = 1 + ε: D (u³) = 3 ε, computed directly and from the theorem's right side.
  u₀ : Dual
  u₀ = pos 1 , pos 1

  check-left : Dε (pow u₀ 3) ≡ (pos 0 , pos 3)
  check-left = refl

  check-right : times 3 (Dε u₀ ⊗d pow u₀ 2) ≡ (pos 0 , pos 3)
  check-right = refl
