import Std

/- Exact finite certificates. Scaled integer statements do not assert a real-field bridge. -/
namespace FiniteCertificates
set_option maxRecDepth 10000
set_option maxHeartbeats 2000000

def dot (a b : List Int) : Int := (a.zipWith (· * ·) b).sum
def matVec (a : List (List Int)) (v : List Int) : List Int := a.map (dot · v)
def scale (n : Int) (v : List Int) := v.map (n * ·)

-- Five times the unnormalized weighted K(3,4) Laplacian.
def lap5 : List (List Int) :=
 [[8,0,0,-2,-2,-2,-2],[0,8,0,-2,-2,-2,-2],[0,0,8,-2,-2,-2,-2],
  [-2,-2,-2,6,0,0,0],[-2,-2,-2,0,6,0,0],
  [-2,-2,-2,0,0,6,0],[-2,-2,-2,0,0,0,6]]
def spectrumBasis : List (Int × List Int) :=
 [(0,[1,1,1,1,1,1,1]),(6,[0,0,0,1,-1,0,0]),
  (6,[0,0,0,1,1,-2,0]),(6,[0,0,0,1,1,1,-3]),
  (8,[1,-1,0,0,0,0,0]),(8,[1,1,-2,0,0,0,0]),
  (14,[4,4,4,-3,-3,-3,-3])]
theorem spectral_eigenpairs : ∀ p ∈ spectrumBasis, matVec lap5 p.2 = scale p.1 p.2 := by decide
theorem spectral_orthogonal : ∀ i : Fin 7, ∀ j : Fin 7, i ≠ j →
 dot spectrumBasis[i.val]!.2 spectrumBasis[j.val]!.2 = 0 := by decide
theorem spectral_nonzero : ∀ p ∈ spectrumBasis, 0 < dot p.2 p.2 := by decide
theorem spectral_equality_vector :
 dot [0,0,0,1,-1,0,0] (matVec lap5 [0,0,0,1,-1,0,0]) =
 6 * dot [0,0,0,1,-1,0,0] [0,0,0,1,-1,0,0] := by decide

-- Three times the constant-coordinate projection; no division is hidden.
def proj3 : List (List Int) := [[1,1,1],[1,1,1],[1,1,1]]
def s3 : List (List Nat) := [[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]]
def permute (p : List Nat) (v : List Int) := p.map (v[·]!)
theorem projection_basis : ∀ v ∈ ([[1,0,0],[0,1,0],[0,0,1]] : List (List Int)),
 matVec proj3 (matVec proj3 v) = scale 3 (matVec proj3 v) := by decide
theorem projection_commutes_basis : ∀ p ∈ s3,
 ∀ v ∈ ([[1,0,0],[0,1,0],[0,0,1]] : List (List Int)),
 matVec proj3 (permute p v) = permute p (matVec proj3 v) := by decide
theorem complement_equation (x y z : Int) :
 (3*x-(x+y+z)) + (3*y-(x+y+z)) + (3*z-(x+y+z)) = 0 := by omega

-- Payoff equations multiplied by six, with strategy numerator (3,2,1).
def game : List (List Int) := [[0,-1,2],[1,0,-3],[-2,3,0]]
theorem game_saddle : matVec game [3,2,1] = [0,0,0] ∧
 [dot [3,2,1] [0,1,-2], dot [3,2,1] [-1,0,3], dot [3,2,1] [2,-3,0]] = [0,0,0] := by decide
-- General scaled simplex inequalities force all optimal column strategies.
theorem game_unique_scaled (x y z d : Int)
 (hs : x+y+z=6*d) (h₁ : -y+2*z ≤ 0) (h₂ : x-3*z ≤ 0)
 (h₃ : -2*x+3*y ≤ 0) : x=3*d ∧ y=2*d ∧ z=d := by omega

-- Complete CRT characterization on natural inputs, including incompatibility.
theorem crt_all (x : Nat) : (x % 8 = 2 ∧ x % 14 = 8) ↔ x % 56 = 50 := by omega
theorem crt_all_int (x : Int) : (x % 8 = 2 ∧ x % 14 = 8) ↔ x % 56 = 50 := by omega
theorem crt_incompatible_int (x : Int) : ¬ (x % 8 = 2 ∧ x % 14 = 9) := by omega
theorem crt_incompatible (x : Nat) : ¬ (x % 8 = 2 ∧ x % 14 = 9) := by omega
theorem bezout : (2 : Int)*8 - 14 = 2 := by decide
theorem modular_power : 7^23 % 31 = (10 : Nat) := by decide

inductive Vertex where | s | a | b | t deriving DecidableEq, Repr
open Vertex
def potential : Vertex → Nat | s => 0 | a => 2 | b => 3 | t => 5
inductive Edge : Vertex → Vertex → Nat → Prop where
 | sa : Edge s a 2 | sb : Edge s b 5 | ab : Edge a b 1
 | at : Edge a t 6 | bt : Edge b t 2
inductive Walk : Vertex → Vertex → Nat → Prop where
 | nil (u) : Walk u u 0
 | cons : Edge u v w → Walk v t c → Walk u t (w+c)
theorem edge_potential {u v w} (h : Edge u v w) : potential v ≤ potential u+w := by
 cases h <;> decide
theorem walk_potential {u v c} (h : Walk u v c) : potential v ≤ potential u+c := by
 induction h with
 | nil u => omega
 | cons he _ ih => have hh := edge_potential he; omega
theorem shortest_lower {c} (h : Walk s t c) : 5 ≤ c := by
 have hh := walk_potential h; simpa [potential] using hh
theorem shortest_witness : Walk s t 5 :=
 .cons .sa (.cons .ab (.cons .bt (.nil t)))
-- Flow ordered sa,sb,ab,at,bt; capacity, conservation, objective, matching cut.
def flowOK (sa sb ab a_t bt : Nat) : Prop :=
 sa ≤ 3 ∧ sb ≤ 2 ∧ ab ≤ 1 ∧ a_t ≤ 2 ∧ bt ≤ 3 ∧
 sa = ab+a_t ∧ sb+ab=bt
theorem flow_witness : flowOK 3 2 1 2 3 := by unfold flowOK; decide
theorem flow_cut_bound (sa sb ab a_t bt : Nat) (h : flowOK sa sb ab a_t bt) : sa+sb ≤ 5 := by
 unfold flowOK at h; omega
theorem flow_value : (3 : Nat)+2=5 ∧ (2 : Nat)+3=5 := by decide

-- x/d,y/d rational-grid LP, for every positive common denominator d.
theorem lp_lower (x y d : Int) (h₁ : 4*d ≤ x+y) (h₂ : 6*d ≤ 3*x+y) :
 9*d ≤ 3*x+2*y := by omega
theorem lp_unique (x y d : Int) (h₁ : 4*d ≤ x+y) (h₂ : 6*d ≤ 3*x+y)
 (hv : 3*x+2*y=9*d) : x=d ∧ y=3*d := by omega
theorem lp_primal_dual :
 (1+3 ≥ 4 ∧ 3*1+3 ≥ 6 ∧ 0 ≤ 1 ∧ 0 ≤ 3 ∧ 3*1+2*3=9 : Prop) ∧
 (0 ≤ (3 : Int) ∧ 0 ≤ (1 : Int) ∧ 3+3*1=2*3 ∧ 3+1=2*2 ∧ 4*3+6*1=2*9) := by decide
theorem audit_reject : ¬ ((0 : Int) ≤ 2 ∧ 2 ≤ 1) := by decide
theorem audit_optimum (x : Int) (h : 1 ≤ x) : 1 ≤ x := h
theorem audit_witness : (1 : Int) ≥ 1 ∧ (1 : Int) ≥ 0 ∧ (1 : Int) ≤ 1 := by decide

-- Finite bounded integer SMT component, not real rational-expression algebra.
theorem bounded_smt (x y : Nat) (hx : x ≤ 4) (_hy : y ≤ 4) :
 x+3*y=7 ↔ (x=4 ∧ y=1) ∨ (x=1 ∧ y=2) := by omega
theorem smt_modulus (x y : Nat) (h : x+3*y=7) : x%3=1 := by omega

-- Exact OLS reference: residual numerators over denominator ten.
def olsResidual : List Int := [1,2,-7,4]
theorem ols_orthogonal : dot olsResidual [1,1,1,1]=0 ∧
 dot olsResidual [0,1,2,3]=0 ∧ dot olsResidual olsResidual=70 := by decide
theorem ols_predictions :
 [10*1-(9+9*0),10*2-(9+9*1),10*2-(9+9*2),10*4-(9+9*3)] = olsResidual := by decide
theorem ridge_stationary :
 matVec [[2,2],[2,5]] [1,2] = [6,12] ∧
 ((1+2*2-6)^2 + 1^2 + 2^2 : Int)=6 := by decide
theorem beta_parameters : (4+3,5+(5-3))=(7,7) ∧
 (7*7*60 : Nat) = 14*14*15 := by decide

def hull : List (Int × Int) := [(0,0),(5,0),(5,2),(0,2)]
def points : List (Int × Int) := [(0,0),(5,0),(5,2),(0,2),(3,1),(2,0),(5,1),(0,0)]
def orient (a b c : Int × Int) : Int :=
 (b.1-a.1)*(c.2-a.2)-(b.2-a.2)*(c.1-a.1)
theorem hull_enclosure : ∀ p ∈ points, 0 ≤ p.1 ∧ p.1 ≤ 5 ∧ 0 ≤ p.2 ∧ p.2 ≤ 2 := by decide
theorem hull_vertices_input : ∀ p ∈ hull, p ∈ points := by decide
theorem hull_turns : orient (0,0) (5,0) (5,2)>0 ∧
 orient (5,0) (5,2) (0,2)>0 ∧ orient (5,2) (0,2) (0,0)>0 ∧
 orient (0,2) (0,0) (5,0)>0 := by decide
theorem hull_twice_area : (0*0+5*2+5*2+0*0 - (0*5+0*5+2*0+2*0) : Int)=20 := by decide
-- Exact orientation after multiplying every coordinate by D=10^20.
theorem delicate_orientation : orient (0,0) (10^20,10^20) (2*10^20,2*10^20+1) = (10^20 : Int) := by decide

def trit (n : Nat) : Fin 3 := ⟨n%3, Nat.mod_lt _ (by decide)⟩
abbrev Word := Fin 3 × Fin 3 × Fin 3 × Fin 3
def encode (u v : Fin 3) : Word :=
 (trit (6-u.val-v.val),trit (9-u.val-2*v.val),u,v)
def syndrome (w : Word) : Fin 3 × Fin 3 :=
 (trit (w.1.val+w.2.2.1.val+w.2.2.2.val),
  trit (w.2.1.val+w.2.2.1.val+2*w.2.2.2.val))
def distance (a b : Word) : Nat :=
 (if a.1=b.1 then 0 else 1)+(if a.2.1=b.2.1 then 0 else 1)+
 (if a.2.2.1=b.2.2.1 then 0 else 1)+(if a.2.2.2=b.2.2.2 then 0 else 1)
theorem code_kernel : ∀ u v : Fin 3, syndrome (encode u v) = (trit 0,trit 0) := by decide
theorem code_distance : ∀ u v u' v' : Fin 3, (u,v) ≠ (u',v') →
 3 ≤ distance (encode u v) (encode u' v') := by decide
theorem code_distance_exact : distance (encode (trit 1) (trit 0)) (encode (trit 0) (trit 0))=3 := by decide
theorem code_injective (u v u' v' : Fin 3) (h : encode u v=encode u' v') : u=u' ∧ v=v' := by
 have hh := congrArg (fun w : Word => (w.2.2.1,w.2.2.2)) h
 exact Prod.mk.inj hh

theorem code_kernel_complete : ∀ w : Word,
 syndrome w = (trit 0,trit 0) ↔ w = encode w.2.2.1 w.2.2.2 := by
 intro ⟨aa,bb,cc,dd⟩; revert aa bb cc dd; decide

def messages : List (Fin 3 × Fin 3) :=
 [(trit 0,trit 0),(trit 0,trit 1),(trit 0,trit 2),
  (trit 1,trit 0),(trit 1,trit 1),(trit 1,trit 2),
  (trit 2,trit 0),(trit 2,trit 1),(trit 2,trit 2)]
def decode (w : Word) := messages.find? (fun m => distance (encode m.1 m.2) w ≤ 1)
theorem decoder_correct : ∀ u v : Fin 3, ∀ w : Word,
 distance (encode u v) w ≤ 1 → decode w = some (u,v) := by
 intro u v ⟨aa,bb,cc,dd⟩; revert u v aa bb cc dd; decide

def addTrit (x y : Fin 3) : Fin 3 := trit (x.val+y.val)
def subTrit (x y : Fin 3) : Fin 3 := trit (x.val+3-y.val)
theorem mask_coordinate_bijection : ∀ x c : Fin 3, ∃ k : Fin 3, addTrit x k=c ∧ ∀ k' : Fin 3, addTrit x k'=c → k'=k := by decide
theorem mask_coordinate_cancel : ∀ x k : Fin 3, subTrit (addTrit x k) k=x := by decide
theorem reused_key_difference : ∀ x y k : Fin 3,
 subTrit (addTrit x k) (addTrit y k)=subTrit x y := by decide

-- Explicit application checks independent of the proof bodies.
namespace ApplicationChecks
example (n : Nat) : (n%8=2 ∧ n%14=8) ↔ n%56=50 := crt_all n
example (c : Nat) (h : Walk s t c) : 5 ≤ c := shortest_lower h
example (x y d : Int) (h₁ : 4*d ≤ x+y) (h₂ : 6*d ≤ 3*x+y) : 9*d ≤ 3*x+2*y := lp_lower x y d h₁ h₂
example (x y : Nat) (hx : x ≤ 4) (_hy : y ≤ 4) :
 x+3*y=7 ↔ (x=4 ∧ y=1) ∨ (x=1 ∧ y=2) := bounded_smt x y hx _hy
example (u v : Fin 3) : syndrome (encode u v)=(trit 0,trit 0) := code_kernel u v

example : ∀ p ∈ spectrumBasis, matVec lap5 p.2=scale p.1 p.2 := spectral_eigenpairs
example : ∀ p ∈ s3, ∀ v ∈ ([[1,0,0],[0,1,0],[0,0,1]] : List (List Int)),
 matVec proj3 (permute p v)=permute p (matVec proj3 v) := projection_commutes_basis
example (x y z d : Int) (hs : x+y+z=6*d) (h₁ : -y+2*z ≤ 0)
 (h₂ : x-3*z ≤ 0) (h₃ : -2*x+3*y ≤ 0) : x=3*d ∧ y=2*d ∧ z=d :=
 game_unique_scaled x y z d hs h₁ h₂ h₃
example : flowOK 3 2 1 2 3 := flow_witness
example : ¬ ((0 : Int) ≤ 2 ∧ 2 ≤ 1) := audit_reject
example : dot olsResidual [1,1,1,1]=0 ∧ dot olsResidual [0,1,2,3]=0 ∧
 dot olsResidual olsResidual=70 := ols_orthogonal
example : ∀ p ∈ points, 0 ≤ p.1 ∧ p.1 ≤ 5 ∧ 0 ≤ p.2 ∧ p.2 ≤ 2 := hull_enclosure
example (u v : Fin 3) (w : Word) (h : distance (encode u v) w ≤ 1) :
 decode w=some (u,v) := decoder_correct u v w h
example (x y k : Fin 3) : subTrit (addTrit x k) (addTrit y k)=subTrit x y :=
 reused_key_difference x y k
end ApplicationChecks

#print axioms spectral_eigenpairs
#print axioms spectral_orthogonal
#print axioms spectral_nonzero
#print axioms spectral_equality_vector
#print axioms projection_basis
#print axioms projection_commutes_basis
#print axioms complement_equation
#print axioms game_saddle
#print axioms game_unique_scaled
#print axioms crt_all
#print axioms crt_all_int
#print axioms crt_incompatible_int
#print axioms crt_incompatible
#print axioms bezout
#print axioms modular_power
#print axioms edge_potential
#print axioms walk_potential
#print axioms shortest_lower
#print axioms shortest_witness
#print axioms flow_witness
#print axioms flow_cut_bound
#print axioms flow_value
#print axioms lp_lower
#print axioms lp_unique
#print axioms lp_primal_dual
#print axioms audit_reject
#print axioms audit_optimum
#print axioms audit_witness
#print axioms bounded_smt
#print axioms smt_modulus
#print axioms ols_orthogonal
#print axioms ols_predictions
#print axioms ridge_stationary
#print axioms beta_parameters
#print axioms hull_enclosure
#print axioms hull_vertices_input
#print axioms hull_turns
#print axioms hull_twice_area
#print axioms delicate_orientation
#print axioms code_kernel
#print axioms code_distance
#print axioms code_distance_exact
#print axioms code_injective
#print axioms code_kernel_complete
#print axioms decoder_correct
#print axioms mask_coordinate_bijection
#print axioms mask_coordinate_cancel
#print axioms reused_key_difference
end FiniteCertificates
