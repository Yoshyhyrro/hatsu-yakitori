-- CayleyDicksonQuiver.AbelianCurse.FrobeniusDefect
--
-- AC11 candidate.  The Frobenius defect of the IKZ derivations as a second
-- operator for the integral curvature lattices of the AC4 probe.
--
-- The derivations ∂_l of `FMZVDerivation` commute, and modulo a prime p
--
--     ∂_{pl} ≡ ∂_l^p    (mod p).
--
-- (Sketch, not formalized: with u = x⁻¹ - z⁻¹ in a completion, ∂_n u = -z^n u
-- and ∂_n z = 0, so ∂_l^p u = (-1)^p z^{pl} u ≡ ∂_{pl} u.)  The defect
--
--     δ_{p,l} = (∂_{pl} - ∂_l^p) / p
--
-- is therefore an integral operator.  It has the shape of Buium's arithmetic
-- derivation of AC6, δ(a) = (φ(a) - a^p) / p, with the lift l ↦ pl in the
-- place of the Frobenius lift φ and the p-th power of ∂_l in the place of a^p.
--
-- The Abelian-Curse shape, in the smallest case p = 2, l = 2, at degree 6.
-- Let B ⊂ A_6(ℤ) be the span of ∂_2 A_4 and ∂_4 A_2 (the linear part of the
-- curvature lattice of the pair (∂_2, ∂_4)).  Over ℚ, δ_{2,2}(w) lies in the
-- span of B, since 2 δ_{2,2}(w) = ∂_4 w - ∂_2 (∂_2 w) does; so the rational
-- class (the coarse invariant) cannot see it.  Over ℤ it is not in B: the
-- defect produces exactly the classes that the rational picture loses.
--
-- Proved here, `--safe`, no postulates or holes:
--
--   * `defect-even-x`, `defect-even-y`: (∂_4 - ∂_2²) has even coefficients on
--     the generators x and y (the congruence on generators only).
--   * `frob-xx` ... `frob-yy`: for the four words w of A_2,
--     ∂_4 w - ∂_2 (∂_2 w) = 2 δ(w), with δ(w) given explicitly.
--   * `two-δ-in-B-*`: 2 δ(w) is an integer combination of the 20 generators
--     of B, with the coefficient row computed from ∂_2 w, not entered by hand.
--   * `δ-not-in-B-*` and `combo-*-not-in-B`: δ(xy), δ(yx), δ(yy) and all seven
--     nonzero 0/1 combinations of them are not in B (certificates λ₁, λ₂, λ₃,
--     even on B, Lemma 2').  So they generate a subgroup (ℤ/2)³ of the torsion
--     of A_6(ℤ) / B.
--   * `vacuum-relation`: δ(xx) + δ(xy) + δ(yx) + δ(yy) = 0, because the sum is
--     the defect of z² and ∂_l z = 0 (`defect-z²`).
--
-- Computed outside Agda (exact Smith normal form, `note/AbelianCurseHypotheses
-- .lagda.md`, AC11): the torsion of A_6(ℤ) / B is exactly (ℤ/2)³, rank B = 18,
-- and B + δ(A_2) is saturated, so the defect produces all of the torsion here.
-- Not proved in Agda: that the torsion is no larger than (ℤ/2)³; the
-- congruence for all polynomials and all (p, l); anything beyond this degree.
-- (`PeriodicWords.even-word` proves, for p = 2 in any ring, that a defect
-- that is even on the letters is even on every word; its instantiation in
-- the free algebra is not formalized.)
--
-- Type-checked under Agda 2.6.3 / standard-library 2.1.1 only.
module CayleyDicksonQuiver.AbelianCurse.FrobeniusDefect where

open import CayleyDicksonQuiver.AbelianCurse.FreeLie
  using (NCWord; NCPoly; word-eq; nc-add-sum; nc-scale; nc-sub)
open import CayleyDicksonQuiver.AbelianCurse.FMZVDerivation
  using (partial; zpow)
open import CayleyDicksonQuiver.AbelianCurse.Ext1Extraction
  using (Row; Mat; dot; mat-vec)
open import CayleyDicksonQuiver.AbelianCurse.SecondOperatorLemmas
  using (vec-mat; AllDiv; left-kernel-mod-annihilates-image-gen)
open import CayleyDicksonQuiver.AbelianCurse.TruncatedCurvatureTorsion
  using (wd; t; poly; mono; words; coeff; lincomb; coeff-lincomb; alldiv?)

open import Data.Bool using (if_then_else_)
open import Data.Integer using (ℤ; -_) renaming (+_ to pos)
open import Data.Integer.Divisibility.Signed using (_∣_; _∣?_)
open import Data.List using (List; []; _∷_; _++_; map)
open import Data.Unit using (tt)
open import Relation.Binary.PropositionalEquality
  using (_≡_; refl; sym; trans; cong; cong₂; subst)
open import Relation.Nullary using (¬_)
open import Relation.Nullary.Decidable using (toWitness; toWitnessFalse)

------------------------------------------------------------------------
-- The defect
------------------------------------------------------------------------

-- ∂_4 p - ∂_2 (∂_2 p); δ(w) is half of it on a word w.
defect : NCPoly → NCPoly
defect p = nc-sub (partial 4 p) (partial 2 (partial 2 p))

A₂ A₄ A₅ A₆ : List NCWord
A₂ = words 2
A₄ = words 4
A₅ = words 5
A₆ = words 6

-- The congruence ∂_4 ≡ ∂_2² (mod 2) on the generators.
defect-even-x : AllDiv (pos 2) (map (λ w → coeff w (defect (mono (wd "x")))) A₅)
defect-even-x = toWitness {a? = alldiv? (pos 2) (map (λ w → coeff w (defect (mono (wd "x")))) A₅)} tt

defect-even-y : AllDiv (pos 2) (map (λ w → coeff w (defect (mono (wd "y")))) A₅)
defect-even-y = toWitness {a? = alldiv? (pos 2) (map (λ w → coeff w (defect (mono (wd "y")))) A₅)} tt

δ-xx δ-xy δ-yx δ-yy : NCPoly
δ-xx = poly
  ( t "xxxxxy" (pos 1) ∷ t "xxxxyx" (pos 1) ∷ t "xxxxyy" (pos 1) ∷ t "xxxyyx" (pos 1)
  ∷ t "xyxxyx" (pos 1) ∷ t "xyxyyx" (pos 1) ∷ t "xyyxxy" (- pos 1) ∷ t "xyyxyy" (- pos 1)
  ∷ [] )
δ-xy = poly
  ( t "xxxxxy" (- pos 1) ∷ t "xxxyyy" (pos 1) ∷ t "xyxxyy" (pos 1) ∷ t "xyxyyy" (pos 1)
  ∷ t "xyyxxy" (pos 1) ∷ t "xyyxyy" (pos 1)
  ∷ [] )
δ-yx = poly
  ( t "xxxxyx" (- pos 1) ∷ t "xxxyyx" (- pos 1) ∷ t "xxyxxy" (pos 1) ∷ t "xxyxyy" (pos 1)
  ∷ t "xyxxyx" (- pos 1) ∷ t "xyxyyx" (- pos 1) ∷ t "xyyxxy" (pos 1) ∷ t "xyyxyy" (pos 1)
  ∷ t "yxxxxy" (pos 1) ∷ t "yxxxyy" (pos 1) ∷ t "yxyxxy" (pos 1) ∷ t "yxyxyy" (pos 1)
  ∷ [] )
δ-yy = poly
  ( t "xxxxyy" (- pos 1) ∷ t "xxxyyy" (- pos 1) ∷ t "xxyxxy" (- pos 1) ∷ t "xxyxyy" (- pos 1)
  ∷ t "xyxxyy" (- pos 1) ∷ t "xyxyyy" (- pos 1) ∷ t "xyyxxy" (- pos 1) ∷ t "xyyxyy" (- pos 1)
  ∷ t "yxxxxy" (- pos 1) ∷ t "yxxxyy" (- pos 1) ∷ t "yxyxxy" (- pos 1) ∷ t "yxyxyy" (- pos 1)
  ∷ [] )

frob-xx : nc-sub (defect (mono (wd "xx"))) (nc-scale (pos 2) δ-xx) ≡ []
frob-xx = refl

frob-xy : nc-sub (defect (mono (wd "xy"))) (nc-scale (pos 2) δ-xy) ≡ []
frob-xy = refl

frob-yx : nc-sub (defect (mono (wd "yx"))) (nc-scale (pos 2) δ-yx) ≡ []
frob-yx = refl

frob-yy : nc-sub (defect (mono (wd "yy"))) (nc-scale (pos 2) δ-yy) ≡ []
frob-yy = refl

-- The four classes satisfy one relation: their sum is the defect of
-- z² = xx + xy + yx + yy, and ∂_l kills z.
defect-z² : defect (zpow 2) ≡ []
defect-z² = refl

vacuum-relation : nc-add-sum (nc-add-sum δ-xx δ-xy) (nc-add-sum δ-yx δ-yy) ≡ []
vacuum-relation = refl

------------------------------------------------------------------------
-- The lattice B and its coefficient matrix
------------------------------------------------------------------------

-- Generators, in this order: ∂_2 b for b ∈ A₄, then ∂_4 a for a ∈ A₂.
B-gens : List NCPoly
B-gens = map (λ b → partial 2 (mono b)) A₄ ++ map (λ a → partial 4 (mono a)) A₂

coeffs₆ : NCPoly → Row
coeffs₆ p = map (λ w → coeff w p) A₆

Bmat : Mat
Bmat = map (λ w → map (coeff w) B-gens) A₆

private
  coeffs-on : (gs : List NCPoly) (ws : List NCWord) (cs : Row) →
    map (λ w → coeff w (lincomb cs gs)) ws ≡
    map (λ row → dot row cs) (map (λ w → map (coeff w) gs) ws)
  coeffs-on gs []       cs = refl
  coeffs-on gs (w ∷ ws) cs = cong₂ _∷_ (coeff-lincomb w cs gs) (coeffs-on gs ws cs)

coeffs₆-lincomb : (cs : Row) → coeffs₆ (lincomb cs B-gens) ≡ mat-vec Bmat cs
coeffs₆-lincomb cs = coeffs-on B-gens A₆ cs

------------------------------------------------------------------------
-- 2 δ(w) ∈ B, with the combination computed from ∂_2 w
------------------------------------------------------------------------

-- ∂_4 w - ∂_2 (∂_2 w) = ∂_4 w - Σ_b c_b ∂_2 b, where ∂_2 w = Σ_b c_b b.
row-for : NCWord → Row
row-for w =
  map (λ b → - coeff b (partial 2 (mono w))) A₄ ++
  map (λ a → if word-eq a w then pos 1 else pos 0) A₂

two-δ-in-B-xx : coeffs₆ (nc-scale (pos 2) δ-xx) ≡ coeffs₆ (lincomb (row-for (wd "xx")) B-gens)
two-δ-in-B-xx = refl

two-δ-in-B-xy : coeffs₆ (nc-scale (pos 2) δ-xy) ≡ coeffs₆ (lincomb (row-for (wd "xy")) B-gens)
two-δ-in-B-xy = refl

two-δ-in-B-yx : coeffs₆ (nc-scale (pos 2) δ-yx) ≡ coeffs₆ (lincomb (row-for (wd "yx")) B-gens)
two-δ-in-B-yx = refl

two-δ-in-B-yy : coeffs₆ (nc-scale (pos 2) δ-yy) ≡ coeffs₆ (lincomb (row-for (wd "yy")) B-gens)
two-δ-in-B-yy = refl

------------------------------------------------------------------------
-- δ(xy), δ(yx), δ(yy) are independent classes of order 2 modulo B
------------------------------------------------------------------------

-- Certificates: even on every generator of B; λ_i is odd on the i-th of
-- δ(xy), δ(yx), δ(yy) and even on the other two.
λ₁ λ₂ λ₃ : Row
λ₁ = coeffs₆ (poly
  ( t "xxxxxy" (pos 1) ∷ t "xxyyxx" (pos 1) ∷ t "xxyyxy" (pos 1) ∷ t "yyxxxy" (pos 1) ∷ [] ))
λ₂ = coeffs₆ (poly
  ( t "xxxxyy" (pos 1) ∷ t "xxyxxx" (pos 1) ∷ t "xxyyyy" (pos 1) ∷ t "yxxxyy" (pos 1)
  ∷ t "yxyyyy" (pos 1) ∷ [] ))
λ₃ = coeffs₆ (poly
  ( t "xxxxyy" (pos 1) ∷ t "xxxyxx" (pos 1) ∷ t "xxyyyy" (pos 1) ∷ t "xyyyxx" (pos 1)
  ∷ t "yyxxyy" (pos 1) ∷ [] ))

λ₁-even-on-B : AllDiv (pos 2) (vec-mat λ₁ Bmat)
λ₁-even-on-B = toWitness {a? = alldiv? (pos 2) (vec-mat λ₁ Bmat)} tt

λ₂-even-on-B : AllDiv (pos 2) (vec-mat λ₂ Bmat)
λ₂-even-on-B = toWitness {a? = alldiv? (pos 2) (vec-mat λ₂ Bmat)} tt

λ₃-even-on-B : AllDiv (pos 2) (vec-mat λ₃ Bmat)
λ₃-even-on-B = toWitness {a? = alldiv? (pos 2) (vec-mat λ₃ Bmat)} tt

-- If λ is divisible by d on every generator but not on p, then p is not an
-- integer combination of the generators (Lemma 2').
not-in-B : (d : ℤ) (lam : Row) → AllDiv d (vec-mat lam Bmat) →
  (p : NCPoly) → ¬ (d ∣ dot lam (coeffs₆ p)) →
  (cs : Row) → ¬ (coeffs₆ p ≡ coeffs₆ (lincomb cs B-gens))
not-in-B d lam hd p nd cs h =
  nd (subst (d ∣_) (sym (cong (dot lam) (trans h (coeffs₆-lincomb cs))))
            (left-kernel-mod-annihilates-image-gen d lam Bmat cs hd))

combo : ℤ → ℤ → ℤ → NCPoly
combo e₁ e₂ e₃ =
  nc-add-sum (nc-add-sum (nc-scale e₁ δ-xy) (nc-scale e₂ δ-yx)) (nc-scale e₃ δ-yy)

NotInB : NCPoly → Set
NotInB p = (cs : Row) → ¬ (coeffs₆ p ≡ coeffs₆ (lincomb cs B-gens))

δ-not-in-B-xy : NotInB δ-xy
δ-not-in-B-xy = not-in-B (pos 2) λ₁ λ₁-even-on-B δ-xy
  (toWitnessFalse {a? = pos 2 ∣? dot λ₁ (coeffs₆ δ-xy)} tt)

δ-not-in-B-yx : NotInB δ-yx
δ-not-in-B-yx = not-in-B (pos 2) λ₂ λ₂-even-on-B δ-yx
  (toWitnessFalse {a? = pos 2 ∣? dot λ₂ (coeffs₆ δ-yx)} tt)

δ-not-in-B-yy : NotInB δ-yy
δ-not-in-B-yy = not-in-B (pos 2) λ₃ λ₃-even-on-B δ-yy
  (toWitnessFalse {a? = pos 2 ∣? dot λ₃ (coeffs₆ δ-yy)} tt)

-- All seven nonzero 0/1 combinations, each refuted by the certificate of a
-- coordinate that is 1.
combo-100-not-in-B : NotInB (combo (pos 1) (pos 0) (pos 0))
combo-100-not-in-B = not-in-B (pos 2) λ₁ λ₁-even-on-B (combo (pos 1) (pos 0) (pos 0))
  (toWitnessFalse {a? = pos 2 ∣? dot λ₁ (coeffs₆ (combo (pos 1) (pos 0) (pos 0)))} tt)

combo-010-not-in-B : NotInB (combo (pos 0) (pos 1) (pos 0))
combo-010-not-in-B = not-in-B (pos 2) λ₂ λ₂-even-on-B (combo (pos 0) (pos 1) (pos 0))
  (toWitnessFalse {a? = pos 2 ∣? dot λ₂ (coeffs₆ (combo (pos 0) (pos 1) (pos 0)))} tt)

combo-001-not-in-B : NotInB (combo (pos 0) (pos 0) (pos 1))
combo-001-not-in-B = not-in-B (pos 2) λ₃ λ₃-even-on-B (combo (pos 0) (pos 0) (pos 1))
  (toWitnessFalse {a? = pos 2 ∣? dot λ₃ (coeffs₆ (combo (pos 0) (pos 0) (pos 1)))} tt)

combo-110-not-in-B : NotInB (combo (pos 1) (pos 1) (pos 0))
combo-110-not-in-B = not-in-B (pos 2) λ₁ λ₁-even-on-B (combo (pos 1) (pos 1) (pos 0))
  (toWitnessFalse {a? = pos 2 ∣? dot λ₁ (coeffs₆ (combo (pos 1) (pos 1) (pos 0)))} tt)

combo-101-not-in-B : NotInB (combo (pos 1) (pos 0) (pos 1))
combo-101-not-in-B = not-in-B (pos 2) λ₁ λ₁-even-on-B (combo (pos 1) (pos 0) (pos 1))
  (toWitnessFalse {a? = pos 2 ∣? dot λ₁ (coeffs₆ (combo (pos 1) (pos 0) (pos 1)))} tt)

combo-011-not-in-B : NotInB (combo (pos 0) (pos 1) (pos 1))
combo-011-not-in-B = not-in-B (pos 2) λ₂ λ₂-even-on-B (combo (pos 0) (pos 1) (pos 1))
  (toWitnessFalse {a? = pos 2 ∣? dot λ₂ (coeffs₆ (combo (pos 0) (pos 1) (pos 1)))} tt)

combo-111-not-in-B : NotInB (combo (pos 1) (pos 1) (pos 1))
combo-111-not-in-B = not-in-B (pos 2) λ₁ λ₁-even-on-B (combo (pos 1) (pos 1) (pos 1))
  (toWitnessFalse {a? = pos 2 ∣? dot λ₁ (coeffs₆ (combo (pos 1) (pos 1) (pos 1)))} tt)
