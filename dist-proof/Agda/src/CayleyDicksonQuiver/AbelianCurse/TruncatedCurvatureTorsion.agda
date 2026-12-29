-- CayleyDicksonQuiver.AbelianCurse.TruncatedCurvatureTorsion
--
-- AC4 probe, integral form.  The twisted lifts ∇_l = ∂_l + L_{a_l} of the
-- commuting pair (∂_2, ∂_3) of `FMZVDerivation`, on the truncation
-- T_6 = ℚ⟨x,y⟩ / (degree ≥ 6), at the resonant shift s = 0
-- (a_2 ∈ A_2, a_3 ∈ A_3).  Their curvature
--
--     F(a_2, a_3) = ∂_2 a_3 - ∂_3 a_2 + [a_2, a_3]          (`curvature`)
--
-- lies in the top degree A_5, which is central in T_6.  Let L ⊂ A_5(ℤ) be
-- the ℤ-span of all curvature values.  It is spanned by the 44
-- `generators`: F(a, 0) for the four words a of A_2, F(0, b) for the
-- eight words b of A_3, and the polarisations
-- F(a, b) - F(a, 0) - F(0, b) = [a, b] (`polar-is-bracket`).  (That these
-- span L and not less is the bilinearity of [_,_] and linearity of ∂_l,
-- argued in the note, not proved here.)
--
-- Proved here, `--safe`, no postulates or holes:
--
--   * `six-v-identity`: for v = xxyxy + xxyyy,
--       6 v = ∂_2(-xxx + xxy - yxy - yyy) - ∂_3(-xx + 2 xy) + (10 brackets),
--     as an identity of `NCPoly`, and `six-v-in-L`: the same in the form
--     coeffs (6 v) = coeffs (lincomb c₆ generators).
--   * `v-not-in-L`, `three-v-not-in-L`, `two-v-not-in-L`: for every integer
--     coefficient row cs, the coefficient vectors of v and 3v (resp. 2v)
--     differ from that of `lincomb cs generators`.  The certificates are
--     the functionals lam₂ (even on every generator, odd on v) and lam₃
--     (divisible by 3 on every generator, 2 mod 3 on v); the argument is
--     Lemma 2' of `SecondOperatorLemmas`.  Together: the class of v in
--     A_5(ℤ) / L has order exactly 6 (`order-exactly-6`).
--   * `coeffs-lincomb`: the coefficient extraction is linear, i.e. the
--     coefficient vector of an integer combination of the generators is
--     `mat-vec Lmat cs`.  This is what makes the statements above concern
--     combinations in the free algebra rather than a hand-made matrix.
--   * `dead-*-kills-L`: four functionals (x^5, y^5 and two others) vanish
--     on L (Lemma 2).  So rank L ≤ 28.
--   * `flat-*`: the flat twists (z^2, 0), (0, z^3) and (z^2, z^3) have zero
--     curvature, the bracket included.
--   * `d2-xxx`, `d3-xx`, `v-is-h′-minus-h`, `six-v-explained`: where the 6
--     (the general form, for every periodic word u^k and every prime p, is
--     `PeriodicWords.trace-power`, `tame`, `wild`)
--     comes from.  Modulo brackets ∂_2 (xxx) = 3 h and ∂_3 (xx) = 2 h′
--     (x³ and x² are cyclic words of length 3 and 2), and v = h′ - h; with
--     `three-h-in-L`, `two-h′-in-L`, `h-not-in-L`, `two-h-not-in-L` and
--     `h′-not-in-L`, the classes of h and h′ have order exactly 3 and 2.
--
-- Not proved: rank L = 28 exactly (the lower bound needs a 28x28 minor or
-- an elimination, done only outside Agda), hence not the full statement
-- A_5(ℤ) / L ≅ ℤ^4 ⊕ ℤ/6; that the four dead functionals are the whole
-- dead dual; anything for K ≠ 6.  Exact computations outside Agda (Smith
-- normal form) are recorded in `note/AbelianCurseHypotheses.lagda.md`
-- (AC4 probe, "Integral curvature lattice at K = 6" and "Other resonance
-- points over ℤ").  The new section was type-checked under Agda 2.6.3 /
-- standard-library 2.1.1 only.
module CayleyDicksonQuiver.AbelianCurse.TruncatedCurvatureTorsion where

open import CayleyDicksonQuiver.AbelianCurse.FreeLie
  using (NCWord; NCPoly; word-eq; is-zero; nc-add-term; nc-add-sum;
         nc-scale; nc-neg; nc-sub; nc-mul; nc-lie)
open import CayleyDicksonQuiver.AbelianCurse.FMZVDerivation
  using (partial; zpow)
open import CayleyDicksonQuiver.AbelianCurse.Ext1Extraction
  using (Row; Mat; dot; mat-vec)
open import CayleyDicksonQuiver.AbelianCurse.SecondOperatorLemmas
  using (vec-mat; AllZero; az-[]; az-∷; AllDiv; ad-[]; ad-∷;
         left-kernel-annihilates-image-gen; left-kernel-mod-annihilates-image-gen)

open import Data.Bool using (Bool; true; false; if_then_else_; _∧_)
open import Data.Char using (Char)
open import Data.Integer using (ℤ; _+_; _*_; -_; -[1+_]) renaming (+_ to pos)
open import Data.Integer.Divisibility.Signed using (_∣_; _∣?_)
open import Data.Integer.Properties using (_≟_; +-identityˡ; +-identityʳ; *-zeroʳ; *-comm)
open import Data.List using (List; []; _∷_; _++_; map; concatMap; length; foldr)
open import Data.Nat using (ℕ; zero; suc; _≡ᵇ_)
open import Data.Product using (_×_; _,_)
open import Data.String using (String; toList)
open import Data.Unit using (tt)
open import Relation.Binary.PropositionalEquality
  using (_≡_; refl; sym; trans; cong; cong₂; subst)
open import Relation.Nullary using (¬_; Dec; yes; no)
open import Relation.Nullary.Decidable using (toWitness; toWitnessFalse)
open import Data.Integer.Solver using (module +-*-Solver)
open +-*-Solver using (solve; _:+_; _:*_; _:=_)

------------------------------------------------------------------------
-- Words, literals, and the graded pieces A_n
------------------------------------------------------------------------
-- `false` is x, `true` is y, as in `FreeLie` and `FMZVDerivation`.
-- Polynomial literals are written with strings, e.g. t "xxyxy" (pos 1).

letter : Char → Bool
letter 'y' = true
letter _   = false

wd : String → NCWord
wd s = map letter (toList s)

t : String → ℤ → NCWord × ℤ
t s c = wd s , c

-- `nc-add-sum []` merges repeated words and drops zero coefficients.
poly : List (NCWord × ℤ) → NCPoly
poly ts = nc-add-sum [] ts

mono : NCWord → NCPoly
mono w = (w , pos 1) ∷ []

-- All words of length n, in lexicographic order with x < y.
words : ℕ → List NCWord
words zero    = [] ∷ []
words (suc n) = map (false ∷_) (words n) ++ map (true ∷_) (words n)

A₂ A₃ A₅ : List NCWord
A₂ = words 2
A₃ = words 3
A₅ = words 5

-- `all` is defined locally: its home in the standard library moved in v2.3.
all : {A : Set} → (A → Bool) → List A → Bool
all p []       = true
all p (x ∷ xs) = p x ∧ all p xs

isEmpty : NCPoly → Bool
isEmpty []      = true
isEmpty (_ ∷ _) = false

homogeneous : ℕ → NCPoly → Bool
homogeneous n = all (λ { (w , _) → length w ≡ᵇ n })

------------------------------------------------------------------------
-- Curvature of the twisted pair and the generators of L
------------------------------------------------------------------------

curvature : NCPoly → NCPoly → NCPoly
curvature a₂ a₃ = nc-add-sum (nc-sub (partial 2 a₃) (partial 3 a₂)) (nc-lie a₂ a₃)

polar : NCWord → NCWord → NCPoly
polar a b =
  nc-sub (nc-sub (curvature (mono a) (mono b)) (curvature (mono a) []))
         (curvature [] (mono b))

-- Order: F(a,0) for a ∈ A₂; F(0,b) for b ∈ A₃; polar a b for (a,b) ∈ A₂ × A₃,
-- a outer.  The same order as the rows of `D_full` in the note's experiment.
generators : List NCPoly
generators =
  map (λ a → curvature (mono a) []) A₂ ++
  map (λ b → curvature [] (mono b)) A₃ ++
  concatMap (λ a → map (λ b → polar a b) A₃) A₂

generators-count : length generators ≡ 44
generators-count = refl

generators-in-degree-5 : all (homogeneous 5) generators ≡ true
generators-in-degree-5 = refl

polar-is-bracket :
  all (λ a → all (λ b → isEmpty (nc-sub (polar a b) (nc-lie (mono a) (mono b)))) A₃) A₂
  ≡ true
polar-is-bracket = refl

------------------------------------------------------------------------
-- Coefficients, and the matrix of L
------------------------------------------------------------------------

coeff : NCWord → NCPoly → ℤ
coeff w []             = pos 0
coeff w ((u , c) ∷ ps) = if word-eq w u then c + coeff w ps else coeff w ps

-- Coefficient vector on A₅.
coeffs : NCPoly → Row
coeffs p = map (λ w → coeff w p) A₅

-- Row w of `Lmat` lists the coefficient of w in each generator, so that
-- `mat-vec Lmat cs` is the coefficient vector of Σ_j cs_j g_j.
matrix-of : List NCPoly → Mat
matrix-of gs = map (λ w → map (coeff w) gs) A₅

Lmat : Mat
Lmat = matrix-of generators

lincomb : Row → List NCPoly → NCPoly
lincomb (c ∷ cs) (g ∷ gs) = nc-add-sum (nc-scale c g) (lincomb cs gs)
lincomb _        _        = []

------------------------------------------------------------------------
-- Linearity of `coeff`
------------------------------------------------------------------------

private
  sel : Bool → ℤ → ℤ
  sel true  c = c
  sel false c = pos 0

  sel-zero : (b : Bool) → sel b (pos 0) ≡ pos 0
  sel-zero true  = refl
  sel-zero false = refl

  sel-add : (b : Bool) (c d : ℤ) → sel b (c + d) ≡ sel b c + sel b d
  sel-add true  c d = refl
  sel-add false c d = refl

  sel-scale : (b : Bool) (k d : ℤ) → sel b (k * d) ≡ k * sel b d
  sel-scale true  k d = refl
  sel-scale false k d = sym (*-zeroʳ k)

  if-sel : (b : Bool) (c r : ℤ) → (if b then c + r else r) ≡ sel b c + r
  if-sel true  c r = refl
  if-sel false c r = sym (+-identityˡ r)

  swap : (a b r : ℤ) → a + (b + r) ≡ b + (a + r)
  swap = solve 3 (λ A B R → A :+ (B :+ R) := B :+ (A :+ R)) refl

  assoc3 : (a b r : ℤ) → a + (b + r) ≡ (a + b) + r
  assoc3 = solve 3 (λ A B R → A :+ (B :+ R) := (A :+ B) :+ R) refl

  rot : (a b r : ℤ) → (a + b) + r ≡ b + (a + r)
  rot = solve 3 (λ A B R → (A :+ B) :+ R := B :+ (A :+ R)) refl

  distrib : (k a b : ℤ) → k * (a + b) ≡ k * a + k * b
  distrib = solve 3 (λ K A B → K :* (A :+ B) := K :* A :+ K :* B) refl

  word-eq-sound : (u v : NCWord) → word-eq u v ≡ true → u ≡ v
  word-eq-sound []           []           _ = refl
  word-eq-sound (false ∷ xs) (false ∷ ys) h = cong (false ∷_) (word-eq-sound xs ys h)
  word-eq-sound (true ∷ xs)  (true ∷ ys)  h = cong (true ∷_)  (word-eq-sound xs ys h)
  word-eq-sound []           (_ ∷ _)      ()
  word-eq-sound (false ∷ _)  []           ()
  word-eq-sound (false ∷ _)  (true ∷ _)   ()
  word-eq-sound (true ∷ _)   []           ()
  word-eq-sound (true ∷ _)   (false ∷ _)  ()

  is-zero-sound : (c : ℤ) → is-zero c ≡ true → c ≡ pos 0
  is-zero-sound (pos zero)    _  = refl
  is-zero-sound (pos (suc _)) ()
  is-zero-sound -[1+ _ ]      ()

δ : NCWord → NCWord → ℤ → ℤ
δ w u c = sel (word-eq w u) c

coeff-cons : (w u : NCWord) (c : ℤ) (ps : NCPoly) →
  coeff w ((u , c) ∷ ps) ≡ δ w u c + coeff w ps
coeff-cons w u c ps = if-sel (word-eq w u) c (coeff w ps)

coeff-add-term : (w u : NCWord) (c : ℤ) (p : NCPoly) →
  coeff w (nc-add-term u c p) ≡ δ w u c + coeff w p
coeff-add-term w u c [] with is-zero c in ez
... | true  =
  sym (trans (+-identityʳ (δ w u c))
             (trans (cong (δ w u) (is-zero-sound c ez)) (sel-zero (word-eq w u))))
... | false = coeff-cons w u c []
coeff-add-term w u c ((v , d) ∷ xs) with word-eq u v in euv
... | false =
  trans (coeff-cons w v d (nc-add-term u c xs))
  (trans (cong (δ w v d +_) (coeff-add-term w u c xs))
  (trans (swap (δ w v d) (δ w u c) (coeff w xs))
         (cong (δ w u c +_) (sym (coeff-cons w v d xs)))))
... | true with is-zero (c + d) in ez
...   | true rewrite word-eq-sound u v euv =
  sym (trans (cong (δ w v c +_) (coeff-cons w v d xs))
      (trans (assoc3 (δ w v c) (δ w v d) (coeff w xs))
      (trans (cong (_+ coeff w xs)
                   (trans (sym (sel-add (word-eq w v) c d))
                   (trans (cong (δ w v) (is-zero-sound (c + d) ez))
                          (sel-zero (word-eq w v)))))
             (+-identityˡ (coeff w xs)))))
...   | false rewrite word-eq-sound u v euv =
  trans (coeff-cons w v (c + d) xs)
  (trans (cong (_+ coeff w xs) (sel-add (word-eq w v) c d))
  (trans (sym (assoc3 (δ w v c) (δ w v d) (coeff w xs)))
         (cong (δ w v c +_) (sym (coeff-cons w v d xs)))))

coeff-add-sum : (w : NCWord) (p q : NCPoly) →
  coeff w (nc-add-sum p q) ≡ coeff w p + coeff w q
coeff-add-sum w p []             = sym (+-identityʳ (coeff w p))
coeff-add-sum w p ((u , c) ∷ qs) =
  trans (coeff-add-sum w (nc-add-term u c p) qs)
  (trans (cong (_+ coeff w qs) (coeff-add-term w u c p))
  (trans (rot (δ w u c) (coeff w p) (coeff w qs))
         (cong (coeff w p +_) (sym (coeff-cons w u c qs)))))

coeff-scale : (w : NCWord) (k : ℤ) (p : NCPoly) →
  coeff w (nc-scale k p) ≡ k * coeff w p
coeff-scale w k []             = sym (*-zeroʳ k)
coeff-scale w k ((u , d) ∷ ps) with is-zero (k * d) in ez
... | true  =
  trans (coeff-scale w k ps)
  (sym (trans (cong (k *_) (coeff-cons w u d ps))
       (trans (distrib k (δ w u d) (coeff w ps))
       (trans (cong (_+ k * coeff w ps)
                    (trans (sym (sel-scale (word-eq w u) k d))
                    (trans (cong (δ w u) (is-zero-sound (k * d) ez))
                           (sel-zero (word-eq w u)))))
              (+-identityˡ (k * coeff w ps))))))
... | false =
  trans (coeff-cons w u (k * d) (nc-scale k ps))
  (trans (cong₂ _+_ (sel-scale (word-eq w u) k d) (coeff-scale w k ps))
  (trans (sym (distrib k (δ w u d) (coeff w ps)))
         (cong (k *_) (sym (coeff-cons w u d ps)))))

coeff-lincomb : (w : NCWord) (cs : Row) (gs : List NCPoly) →
  coeff w (lincomb cs gs) ≡ dot (map (coeff w) gs) cs
coeff-lincomb w []       []       = refl
coeff-lincomb w []       (g ∷ gs) = refl
coeff-lincomb w (c ∷ cs) []       = refl
coeff-lincomb w (c ∷ cs) (g ∷ gs) =
  trans (coeff-add-sum w (nc-scale c g) (lincomb cs gs))
        (cong₂ _+_ (trans (coeff-scale w c g) (*-comm c (coeff w g)))
                   (coeff-lincomb w cs gs))

private
  coeffs-on : (gs : List NCPoly) (ws : List NCWord) (cs : Row) →
    map (λ w → coeff w (lincomb cs gs)) ws ≡
    map (λ row → dot row cs) (map (λ w → map (coeff w) gs) ws)
  coeffs-on gs []       cs = refl
  coeffs-on gs (w ∷ ws) cs = cong₂ _∷_ (coeff-lincomb w cs gs) (coeffs-on gs ws cs)

-- The coefficient vector of an integer combination of the generators is
-- `Lmat` applied to the coefficients: L, as a set of coefficient vectors,
-- is the image of `mat-vec Lmat`.
coeffs-lincomb : (cs : Row) → coeffs (lincomb cs generators) ≡ mat-vec Lmat cs
coeffs-lincomb cs = coeffs-on generators A₅ cs

------------------------------------------------------------------------
-- Decision procedures for the certificate hypotheses
------------------------------------------------------------------------

alldiv? : (d : ℤ) (r : Row) → Dec (AllDiv d r)
alldiv? d []       = yes ad-[]
alldiv? d (x ∷ xs) with d ∣? x | alldiv? d xs
... | yes p | yes q = yes (ad-∷ p q)
... | no ¬p | _     = no (λ { (ad-∷ p _) → ¬p p })
... | yes _ | no ¬q = no (λ { (ad-∷ _ q) → ¬q q })

allzero? : (r : Row) → Dec (AllZero r)
allzero? []       = yes az-[]
allzero? (x ∷ xs) with x ≟ pos 0 | allzero? xs
... | yes p | yes q = yes (az-∷ p q)
... | no ¬p | _     = no (λ { (az-∷ p _) → ¬p p })
... | yes _ | no ¬q = no (λ { (az-∷ _ q) → ¬q q })

------------------------------------------------------------------------
-- The element v, and 6 v ∈ L
------------------------------------------------------------------------

v : NCPoly
v = poly (t "xxyxy" (pos 1) ∷ t "xxyyy" (pos 1) ∷ [])

α : NCPoly   -- the twist a_3 ∈ A_3 (enters through ∂_2)
α = poly (t "xxx" (- pos 1) ∷ t "xxy" (pos 1) ∷ t "yxy" (- pos 1) ∷ t "yyy" (- pos 1) ∷ [])

β : NCPoly   -- the twist a_2 ∈ A_2 (enters through -∂_3)
β = poly (t "xx" (- pos 1) ∷ t "xy" (pos 2) ∷ [])

private
  br : ℤ → String → String → NCPoly
  br g a b = nc-scale g (nc-lie (mono (wd a)) (mono (wd b)))

brackets : NCPoly
brackets = foldr nc-add-sum []
  ( br (- pos 1) "xx" "xxy" ∷ br (pos 1) "xx" "yyy"
  ∷ br (- pos 1) "xy" "xxy" ∷ br (- pos 1) "xy" "xyx" ∷ br (pos 2) "xy" "xyy"
  ∷ br (pos 1) "xy" "yxx" ∷ br (- pos 1) "xy" "yyx"
  ∷ br (- pos 2) "yy" "xxy" ∷ br (- pos 1) "yy" "xyy" ∷ br (pos 1) "yy" "yxx"
  ∷ [] )

-- 6 v = ∂_2 α - ∂_3 β + brackets, in the free algebra.
six-v-identity :
  nc-sub (nc-scale (pos 6) v)
         (nc-add-sum (nc-sub (partial 2 α) (partial 3 β)) brackets) ≡ []
six-v-identity = refl

-- The same combination, read against the generators: β on F(a,0),
-- α on F(0,b), the bracket coefficients on polar a b.
c₆ : Row
c₆ = - pos 1 ∷ pos 2 ∷ pos 0 ∷ pos 0
   ∷ - pos 1 ∷ pos 1 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ - pos 1 ∷ pos 0 ∷ - pos 1
   ∷ pos 0 ∷ - pos 1 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 1
   ∷ pos 0 ∷ - pos 1 ∷ - pos 1 ∷ pos 2 ∷ pos 1 ∷ pos 0 ∷ - pos 1 ∷ pos 0
   ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0
   ∷ pos 0 ∷ - pos 2 ∷ pos 0 ∷ - pos 1 ∷ pos 1 ∷ pos 0 ∷ pos 0 ∷ pos 0
   ∷ []

six-v-in-L : coeffs (nc-scale (pos 6) v) ≡ coeffs (lincomb c₆ generators)
six-v-in-L = refl

------------------------------------------------------------------------
-- v, 2 v, 3 v ∉ L: the certificates lam₂ and lam₃
------------------------------------------------------------------------

lam₂-poly : NCPoly
lam₂-poly = poly
  ( t "xxyxy" (pos 1) ∷ t "xyxxy" (pos 1) ∷ t "xyxyx" (pos 1) ∷ t "xyxyy" (pos 1)
  ∷ t "xyyxy" (pos 1) ∷ t "yxxyx" (pos 1) ∷ t "yxyxx" (pos 1) ∷ t "yxyxy" (pos 1)
  ∷ t "yxyyx" (pos 1) ∷ t "yyxyx" (pos 1)
  ∷ [] )

lam₃-poly : NCPoly
lam₃-poly = poly
  ( t "xxxxy" (- pos 1) ∷ t "xxxyx" (- pos 1) ∷ t "xxxyy" (- pos 1) ∷ t "xxyxx" (- pos 1)
  ∷ t "xxyxy" (pos 1)   ∷ t "xxyyx" (- pos 1) ∷ t "xxyyy" (pos 1)   ∷ t "xyxxx" (- pos 1)
  ∷ t "xyxxy" (pos 1)   ∷ t "xyxyx" (pos 1)   ∷ t "xyyxx" (- pos 1) ∷ t "xyyyx" (pos 1)
  ∷ t "yxxxx" (- pos 1) ∷ t "yxxxy" (- pos 1) ∷ t "yxxyx" (pos 1)   ∷ t "yxxyy" (pos 1)
  ∷ t "yxyxx" (pos 1)   ∷ t "yyxxx" (- pos 1) ∷ t "yyxxy" (pos 1)   ∷ t "yyyxx" (pos 1)
  ∷ [] )

-- A functional on A₅ is its coefficient row: lam(p) = dot lam (coeffs p).
lam₂ lam₃ : Row
lam₂ = coeffs lam₂-poly
lam₃ = coeffs lam₃-poly

lam₂-even-on-L : AllDiv (pos 2) (vec-mat lam₂ Lmat)
lam₂-even-on-L = toWitness {a? = alldiv? (pos 2) (vec-mat lam₂ Lmat)} tt

lam₃-div3-on-L : AllDiv (pos 3) (vec-mat lam₃ Lmat)
lam₃-div3-on-L = toWitness {a? = alldiv? (pos 3) (vec-mat lam₃ Lmat)} tt

lam₂-v : dot lam₂ (coeffs v) ≡ pos 1
lam₂-v = refl

lam₃-v : dot lam₃ (coeffs v) ≡ pos 2
lam₃-v = refl

-- If lam is divisible by d on every generator but not on coeffs p, then p
-- is not an integer combination of the generators (Lemma 2').
not-in-L : (d : ℤ) (lam : Row) → AllDiv d (vec-mat lam Lmat) →
  (p : NCPoly) → ¬ (d ∣ dot lam (coeffs p)) →
  (cs : Row) → ¬ (coeffs p ≡ coeffs (lincomb cs generators))
not-in-L d lam hd p nd cs h =
  nd (subst (d ∣_) (sym (cong (dot lam) (trans h (coeffs-lincomb cs))))
            (left-kernel-mod-annihilates-image-gen d lam Lmat cs hd))

v-not-in-L : (cs : Row) → ¬ (coeffs v ≡ coeffs (lincomb cs generators))
v-not-in-L = not-in-L (pos 2) lam₂ lam₂-even-on-L v
  (toWitnessFalse {a? = pos 2 ∣? dot lam₂ (coeffs v)} tt)

three-v-not-in-L :
  (cs : Row) → ¬ (coeffs (nc-scale (pos 3) v) ≡ coeffs (lincomb cs generators))
three-v-not-in-L = not-in-L (pos 2) lam₂ lam₂-even-on-L (nc-scale (pos 3) v)
  (toWitnessFalse {a? = pos 2 ∣? dot lam₂ (coeffs (nc-scale (pos 3) v))} tt)

two-v-not-in-L :
  (cs : Row) → ¬ (coeffs (nc-scale (pos 2) v) ≡ coeffs (lincomb cs generators))
two-v-not-in-L = not-in-L (pos 3) lam₃ lam₃-div3-on-L (nc-scale (pos 2) v)
  (toWitnessFalse {a? = pos 3 ∣? dot lam₃ (coeffs (nc-scale (pos 2) v))} tt)

-- 6 v ∈ L and v, 2 v, 3 v ∉ L: the class of v in A_5(ℤ) / L has order 6.
order-exactly-6 :
  coeffs (nc-scale (pos 6) v) ≡ coeffs (lincomb c₆ generators) ×
  ((cs : Row) → ¬ (coeffs v ≡ coeffs (lincomb cs generators))) ×
  ((cs : Row) → ¬ (coeffs (nc-scale (pos 2) v) ≡ coeffs (lincomb cs generators))) ×
  ((cs : Row) → ¬ (coeffs (nc-scale (pos 3) v) ≡ coeffs (lincomb cs generators)))
order-exactly-6 = six-v-in-L , v-not-in-L , two-v-not-in-L , three-v-not-in-L

------------------------------------------------------------------------
-- The dead dual: four functionals that vanish on L (rank L ≤ 28)
------------------------------------------------------------------------

dead₁ dead₂ dead₃ dead₄ : Row
dead₁ = coeffs (poly
  ( t "xxxxy" (- pos 1) ∷ t "xxxyx" (- pos 1) ∷ t "xxxyy" (pos 1)   ∷ t "xxyxx" (- pos 1)
  ∷ t "xxyyx" (pos 1)   ∷ t "xyxxx" (- pos 1) ∷ t "xyxyy" (- pos 1) ∷ t "xyyxx" (pos 1)
  ∷ t "xyyxy" (- pos 1) ∷ t "yxxxx" (- pos 1) ∷ t "yxxxy" (pos 1)   ∷ t "yxyxy" (- pos 1)
  ∷ t "yxyyx" (- pos 1) ∷ t "yyxxx" (pos 1)   ∷ t "yyxyx" (- pos 1)
  ∷ [] ))
dead₂ = coeffs (poly (t "xxxxx" (pos 1) ∷ []))
dead₃ = coeffs (poly
  ( t "xxyxy" (- pos 1) ∷ t "xxyyy" (pos 1)   ∷ t "xyxxy" (- pos 1) ∷ t "xyxyx" (- pos 1)
  ∷ t "xyyyx" (pos 1)   ∷ t "xyyyy" (- pos 1) ∷ t "yxxyx" (- pos 1) ∷ t "yxxyy" (pos 1)
  ∷ t "yxyxx" (- pos 1) ∷ t "yxyyy" (- pos 1) ∷ t "yyxxy" (pos 1)   ∷ t "yyxyy" (- pos 1)
  ∷ t "yyyxx" (pos 1)   ∷ t "yyyxy" (- pos 1) ∷ t "yyyyx" (- pos 1)
  ∷ [] ))
dead₄ = coeffs (poly (t "yyyyy" (pos 1) ∷ []))

kills-L : (r : Row) → AllZero (vec-mat r Lmat) →
  (cs : Row) → dot r (coeffs (lincomb cs generators)) ≡ pos 0
kills-L r h cs =
  trans (cong (dot r) (coeffs-lincomb cs)) (left-kernel-annihilates-image-gen r Lmat cs h)

dead₁-kills-L : (cs : Row) → dot dead₁ (coeffs (lincomb cs generators)) ≡ pos 0
dead₁-kills-L = kills-L dead₁ (toWitness {a? = allzero? (vec-mat dead₁ Lmat)} tt)

dead₂-kills-L : (cs : Row) → dot dead₂ (coeffs (lincomb cs generators)) ≡ pos 0
dead₂-kills-L = kills-L dead₂ (toWitness {a? = allzero? (vec-mat dead₂ Lmat)} tt)

dead₃-kills-L : (cs : Row) → dot dead₃ (coeffs (lincomb cs generators)) ≡ pos 0
dead₃-kills-L = kills-L dead₃ (toWitness {a? = allzero? (vec-mat dead₃ Lmat)} tt)

dead₄-kills-L : (cs : Row) → dot dead₄ (coeffs (lincomb cs generators)) ≡ pos 0
dead₄-kills-L = kills-L dead₄ (toWitness {a? = allzero? (vec-mat dead₄ Lmat)} tt)

------------------------------------------------------------------------
-- The flat twists carry no curvature (the vacuum of the note)
------------------------------------------------------------------------
-- (z^2, 0) and (0, z^3) span H^1 of the linear complex at K = 6; their
-- curvature vanishes, and so does that of their sum, bracket included.

flat-left : curvature (zpow 2) [] ≡ []
flat-left = refl

flat-right : curvature [] (zpow 3) ≡ []
flat-right = refl

flat-both : curvature (zpow 2) (zpow 3) ≡ []
flat-both = refl
------------------------------------------------------------------------
-- Where the 6 comes from: x³ and x² are cyclic words
------------------------------------------------------------------------
-- Modulo the brackets [A₂, A₃], a word of A₅ equals its rotation by two
-- letters, u - rot²(u) = [u₁u₂, u₃u₄u₅], hence its rotation by any number of
-- letters (gcd (2, 5) = 1).  ∂_2 (xxx) is the sum of the three rotations of
-- x x x z y that put x z y in place of one x, and ∂_3 (xx) the sum of the two
-- rotations of x x z z y, so
--
--     ∂_2 (xxx) = 3 h  + B ,     h  = xxxxy + xxxyy               (x³ z y)
--     ∂_3 (xx)  = 2 h′ + B′,     h′ = xxxxy + xxxyy + xxyxy + xxyyy (x² z² y)
--
-- with B, B′ in the bracket span, and v = h′ - h literally.  Hence
-- 6 v = 3 (2 h′) - 2 (3 h) ∈ L, and the 6 is lcm (3, 2): the length of the
-- cyclic word x³ that ∂_2 hits and that of x² that ∂_3 hits.  The
-- certificates lam₃ and lam₂ show h, 2 h ∉ L and h′ ∉ L, so in A₅(ℤ) / L the
-- class of h has order exactly 3, that of h′ exactly 2, and v = h′ - h
-- order 6 (`order-exactly-6`).
--
-- (Outside Agda, for every pair (l, m) with l + m ≤ 11, the same mechanism
-- gives classes of order m / g and l / g, g = gcd (l, m), and the largest
-- invariant factor of the mixed-resonance lattice is l m / g²;
-- see the note.)

h h′ : NCPoly
h  = poly (t "xxxxy" (pos 1) ∷ t "xxxyy" (pos 1) ∷ [])
h′ = poly (t "xxxxy" (pos 1) ∷ t "xxxyy" (pos 1) ∷ t "xxyxy" (pos 1) ∷ t "xxyyy" (pos 1) ∷ [])

bracket-h : NCPoly
bracket-h = foldr nc-add-sum []
  ( br (pos 2) "xx" "xyx" ∷ br (pos 1) "xx" "yxx" ∷ br (pos 2) "xx" "yyx"
  ∷ br (pos 2) "xy" "xxx" ∷ br (pos 1) "xy" "yxx"
  ∷ br (pos 1) "yx" "xxx" ∷ br (pos 1) "yx" "xxy"
  ∷ br (pos 2) "yy" "xxx"
  ∷ [] )

bracket-h′ : NCPoly
bracket-h′ = foldr nc-add-sum []
  ( br (pos 1) "xx" "xyx" ∷ br (pos 1) "xx" "yyx"
  ∷ br (pos 1) "xy" "xxx" ∷ br (pos 1) "xy" "xxy" ∷ br (pos 1) "xy" "xyx"
  ∷ br (pos 1) "xy" "yyx"
  ∷ br (pos 1) "yy" "xxx" ∷ br (pos 1) "yy" "xxy"
  ∷ [] )

-- ∂_2 (xxx) = 3 h + B and ∂_3 (xx) = 2 h′ + B′, as identities of `NCPoly`.
d2-xxx : nc-sub (partial 2 (mono (wd "xxx"))) (nc-add-sum (nc-scale (pos 3) h) bracket-h) ≡ []
d2-xxx = refl

d3-xx : nc-sub (partial 3 (mono (wd "xx"))) (nc-add-sum (nc-scale (pos 2) h′) bracket-h′) ≡ []
d3-xx = refl

v-is-h′-minus-h : nc-sub v (nc-sub h′ h) ≡ []
v-is-h′-minus-h = refl

-- The combination behind `six-v-identity`: 6 v = 3 (∂_3 (xx) - B′) - 2 (∂_2 (xxx) - B).
six-v-explained :
  nc-sub (nc-scale (pos 6) v)
         (nc-sub (nc-scale (pos 3) (nc-sub (partial 3 (mono (wd "xx"))) bracket-h′))
                 (nc-scale (pos 2) (nc-sub (partial 2 (mono (wd "xxx"))) bracket-h)))
  ≡ []
six-v-explained = refl

-- The same, read against the generators: 3 h = F(0, xxx) - B, 2 h′ = -F(xx, 0) - B′.
c₃ c₂′ : Row
c₃ = pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 1 ∷ pos 0 ∷ pos 0 ∷ pos 0
   ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ - pos 2 ∷ pos 0
   ∷ - pos 1 ∷ pos 0 ∷ - pos 2 ∷ pos 0 ∷ - pos 2 ∷ pos 0 ∷ pos 0 ∷ pos 0
   ∷ - pos 1 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ - pos 1 ∷ - pos 1 ∷ pos 0 ∷ pos 0
   ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ - pos 2 ∷ pos 0 ∷ pos 0 ∷ pos 0
   ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0
   ∷ []
c₂′ = - pos 1 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0
   ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ - pos 1 ∷ pos 0
   ∷ pos 0 ∷ pos 0 ∷ - pos 1 ∷ pos 0 ∷ - pos 1 ∷ - pos 1 ∷ - pos 1 ∷ pos 0
   ∷ pos 0 ∷ pos 0 ∷ - pos 1 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0
   ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ - pos 1 ∷ - pos 1 ∷ pos 0 ∷ pos 0
   ∷ pos 0 ∷ pos 0 ∷ pos 0 ∷ pos 0
   ∷ []

three-h-in-L : coeffs (nc-scale (pos 3) h) ≡ coeffs (lincomb c₃ generators)
three-h-in-L = refl

two-h′-in-L : coeffs (nc-scale (pos 2) h′) ≡ coeffs (lincomb c₂′ generators)
two-h′-in-L = refl

h-not-in-L : (cs : Row) → ¬ (coeffs h ≡ coeffs (lincomb cs generators))
h-not-in-L = not-in-L (pos 3) lam₃ lam₃-div3-on-L h
  (toWitnessFalse {a? = pos 3 ∣? dot lam₃ (coeffs h)} tt)

two-h-not-in-L : (cs : Row) → ¬ (coeffs (nc-scale (pos 2) h) ≡ coeffs (lincomb cs generators))
two-h-not-in-L = not-in-L (pos 3) lam₃ lam₃-div3-on-L (nc-scale (pos 2) h)
  (toWitnessFalse {a? = pos 3 ∣? dot lam₃ (coeffs (nc-scale (pos 2) h))} tt)

h′-not-in-L : (cs : Row) → ¬ (coeffs h′ ≡ coeffs (lincomb cs generators))
h′-not-in-L = not-in-L (pos 2) lam₂ lam₂-even-on-L h′
  (toWitnessFalse {a? = pos 2 ∣? dot lam₂ (coeffs h′)} tt)
