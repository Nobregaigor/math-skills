# Independent expanded-analysis forward run

Date: 2026-11-02. Seven supplied problems were answered after following the
appropriate entries and selected guides. No domain evaluation JSON or assessment
criteria were opened. None of the analysis, algorithm, computation, or formalize
guides reviewed here was authored by this evaluator.

The arguments below are deductive mathematics. Exact standard-library diagnostics
ran separately and support selected algebraic and finite calculations. No proof
assistant, scientific package, numerical PDE solver, or formal kernel ran.

## domain-functional-operator

Interpret T as a bounded linear operator on a real or complex Banach space E,
with q=2/5 and norm(T)<=q. For b in E and integer N>=0 define

    u_N = sum_{k=0}^N T^k b.

The series of norms is bounded by norm(b)/(1-q), so completeness gives
u=sum_{k>=0} T^k b. Finite telescoping and continuity of T give
(I-T)u=b. If two solutions differ by w, then w=Tw and norm(w)<=q norm(w),
so w=0. In particular norm(u)<=5 norm(b)/3.

The exact residual identity and tail estimates are

    r_N = b-(I-T)u_N = T^(N+1)b,
    u-u_N = sum_{k=N+1}^infinity T^k b = (I-T)^(-1)r_N,
    norm(r_N) <= (2/5)^(N+1) norm(b),
    norm(u-u_N) <= (5/3)(2/5)^(N+1) norm(b).

For any proposed v, put r=b-(I-T)v. The inverse estimate and the triangle
inequality give the two-sided residual certificate

    (5/7) norm(r) <= norm(u-v) <= (5/3) norm(r).

The right inequality uses norm((I-T)^(-1))<=5/3; the left uses
norm((I-T)(u-v))<=(1+q)norm(u-v). The upper constants are attained for
T=(2/5)I and nonzero b; the residual lower constant is attained for T=-(2/5)I.
For b=0 all truncations are exactly zero. These formulas specify a truncation
index by requiring the displayed upper bound to be below the desired tolerance.

Checking ran: the scalar case b=3, T=2/5, N=4 gave exact error 32/625 and
residual 96/3125, attaining the factor 5/3. The general argument was not formalized.

## domain-pde-variational

Use homogeneous conormal Neumann data. Let Omega be a nonempty bounded connected
Lipschitz domain in R^m. Assume real A is measurable, norm(A)<=M almost everywhere,
and xi^T A xi>=alpha |xi|^2 with alpha>0. Let f be real L2 with integral f=0.
The desired weak statement is

    integral_Omega (A grad u) dot grad v = integral_Omega f v
    for every v in H1(Omega), with integral_Omega u=0.

Let V be the mean-zero closed subspace of H1, with norm_V(u)=norm(grad u)_2.
The mean functional is continuous. The Neumann-Poincare estimate
norm(u)_2<=C_P norm(grad u)_2 on V makes this gradient norm equivalent to the
H1 norm, hence V is Hilbert. Connectedness removes every zero-gradient mode
except one constant; without it each component has its own constant mode.

The inequality can be obtained from the extension-domain Sobolev-Poincare
theorem in [Kinnunen, section 3.6, Theorem 3.47](https://math.aalto.fi/~jkkinnun/files/sobolev_spaces.pdf).
The same section identifies Lipschitz sets as extension domains. For m>=2,
choose max(1,2m/(m+2))<p<min(2,m) and apply Holder on the bounded domain to
its p-to-p* inequality; p*>2. For m=1 the domain is an interval and the
estimate follows directly from the fundamental theorem for H1 functions.

On V set a(u,v)=integral (A grad u) dot grad v and ell(v)=integral f v.
Then |a(u,v)|<=M norm_V(u)norm_V(v), a(u,u)>=alpha norm_V(u)^2,
and norm(ell)<=C_P norm(f)_2. By Hilbert-space Riesz representation define
B and z by (Bu,v)_V=a(u,v) and (z,v)_V=ell(v).
Set tau=alpha/M^2 and F(u)=u-tau(Bu-z). For w=u-v,

    norm_V(F(u)-F(v))^2
      <= (1-2tau alpha+tau^2 M^2)norm_V(w)^2
       = (1-alpha^2/M^2)norm_V(w)^2.

Thus iteration from zero converges to a unique fixed point in V, solving the
weak equation there. For arbitrary v in H1, subtract its mean to obtain v0 in V.
Gradients are unchanged and integral f=0 makes ell(v)=ell(v0), so the equation
holds for every H1 test. This proves the zero-flux Neumann statement.

Testing with u and applying Poincare gives

    norm(grad u)_2 <= (C_P/alpha)norm(f)_2,
    norm(u)_2 <= (C_P^2/alpha)norm(f)_2,
    norm(u)_H1 <= C_P sqrt(1+C_P^2) norm(f)_2/alpha.

For two unnormalized solutions, testing their difference proves its gradient
zero; connectedness makes the difference constant. Mean zero fixes that constant
uniquely. Testing a hypothetical solution with 1 also proves mean-zero forcing
is necessary. Nonsymmetry of A does not affect coercivity or the construction;
it prevents assuming an associated quadratic energy has this full Euler equation.
No PDE discretization or formal checking ran.

## domain-differential-geometry

On y>0 the metric has g_xx=g_yy=y^(-2), g_xy=0, inverse g^ij=y^2 delta_ij.
Its only nonzero coordinate derivatives are partial_y g_xx=partial_y g_yy=-2y^(-3).
Substitution in the Levi-Civita formula gives the only nonzero Christoffel symbols

    Gamma^x_xy=Gamma^x_yx=-1/y,
    Gamma^y_xx=1/y, Gamma^y_yy=-1/y.

Consequently affinely parameterized geodesics satisfy

    x''-2x'y'/y=0,
    y''+((x')^2-(y')^2)/y=0.

Choose R(X,Y)Z=nabla_X nabla_Y Z-nabla_Y nabla_X Z-nabla_[X,Y]Z.
The coordinate fields commute. The symbols give
nabla_x nabla_y partial_y=y^(-2)partial_x and
nabla_y nabla_x partial_y=2y^(-2)partial_x, hence
R(partial_x,partial_y)partial_y=-y^(-2)partial_x.
The sectional numerator is -y^(-4), its area denominator is y^(-4), and
Gaussian curvature is -1 under this convention.

Global completeness requires more than these local coefficients. It follows
here by constructing all initial-data geodesics. For x'(0)=0, take x=x0 and
y=y0 exp((y'(0)/y0)t), including the constant case. If vx=x'(0)!=0, set

    a=x0+y0*vy/vx, R0=sqrt((x0-a)^2+y0^2),
    s0=atanh((x0-a)/R0), c=vx*R0/y0^2,
    x(t)=a+R0*tanh(s0+c*t), y(t)=R0*sech(s0+c*t).

Direct differentiation verifies the equations and all initial coordinates and
velocities. Every expression exists with y(t)>0 for every finite real t.
Local uniqueness of the smooth geodesic ODE therefore proves geodesic completeness.

Metric completeness also follows directly. Curve length is at least the absolute
change of log y. A metric-Cauchy sequence has heights converging to y*>0.
Along curves of length delta between its late points, heights are bounded by
B exp(delta) for a fixed B, so horizontal displacement is at most
B exp(delta)delta. The x coordinates are Cauchy too. The Euclidean limit has
positive height; straight short segments in a neighborhood bounded away from
y=0 have hyperbolic length bounded by a fixed multiple of Euclidean length.
Thus the sequence converges in the metric. No inference from curvature alone was used.

Checking ran: exact Laurent-polynomial differentiation reproduced the symbols
and the curvature contraction. Completeness is deductive, not a numerical check.

## domain-random-matrices-deviations

Let n,d>=1 and kappa=E[X_ij^4]<infinity. Mean zero and variance one imply
E[X_ij^2]=1. For S=X^T X/n,

    Z=trace(S)/d=(1/(nd))sum_{i,j} X_ij^2,
    E Z=1,
    Var Z=(kappa-1)/(nd).

The variance follows because all squared entries are independent and each has
variance kappa-1. For epsilon>0, Chebyshev gives the finite-sample statement

    P(|Z-1|>=epsilon) <= min(1,(kappa-1)/(nd epsilon^2)).

Equivalently the square-root bound with failure allowance delta>0 follows by
choosing epsilon=sqrt((kappa-1)/(nd delta)), when kappa>1. If kappa=1,
the squared entries are one almost surely, so Z=1 almost surely.
With fixed finite kappa and nd tending to infinity, Z converges to one in L2
and in probability. A varying fourth moment requires its ratio to nd to vanish.

This controls the average eigenvalue. It does not derive an empirical spectral
law, edge limit, or exponential tail. Such conclusions need an ensemble theorem
at a specified dimension ratio and convergence mode. As a logical illustration,
I_d and diag(d,0,...,0) have the same normalized trace but very different spectra;
these are examples about trace information, not counterexamples to an iid spectral
theorem. No aspect-ratio regime was supplied for such a theorem here.

Checking ran: for a squared-entry law equally likely 0 or 2, an exact six-entry
enumeration gave E Z=1, Var Z=1/6, and P(|Z-1|>=1/2)=7/32<=2/3.
This finite oracle checks constants; it does not prove the general iid theorem.

## domain-optimization-transport

With the supplied marginals, every feasible two-by-two plan has the form

    pi(t)=[[t,3/5-t],[1/5-t,1/5+t]],  0<=t<=1/5.

Its cost is 14/5-6t, uniquely minimized at t=1/5. The resulting plan is

    pi*=[[1/5,2/5],[0,2/5]], with cost 8/5.

An independent dual certificate uses u=(0,-2), v=(0,3).
Their pair-sum matrix is [[0,3],[-2,1]], entrywise at most the supplied costs.
For any feasible plan gamma, summing these inequalities against gamma gives
cost(gamma)>=a dot u+b dot v=8/5. The candidate attains that bound.
The only strict dual slack is six at cell (2,1), so equality forces that entry
zero; the marginals then force every remaining entry. This also proves uniqueness.

Checking ran: exact Fraction arithmetic verified both marginals, nonnegativity,
all dual inequalities, and equal primal and dual objectives 8/5. No solver ran.

## alg-domain-derandomized-cut

The total nonnegative edge weight is W=12. Independent fair vertex assignments
cut each loopless edge with probability 1/2, so expected weight is 6.
For a partial assignment, fixed crossing edges contribute full weight, fixed
noncrossing edges zero, and every edge with an unfixed endpoint contributes half.
The two conditional values for the next vertex average to the current value.
Choosing the larger and using left on a tie therefore never lowers the guarantee.

The actual conditional choices in order a,b,c,d were:

| Vertex | Value if left | Value if right | Choice |
| --- | --- | --- | --- |
| a | 6 | 6 | left |
| b | 4 | 8 | right |
| c | 15/2 | 17/2 | right |
| d | 9 | 8 | left |

The final cut is left {a,d}, right {b,c}, weight 4+3+2=9 from ab,cd,ac.
The construction checks two conditional completions at each vertex, rather than
enumerating complete cuts. For any finite nonnegative-weight loopless undirected
graph it returns at least W/2>=OPT/2. Rescanning the edges for each decision uses
O(nm) exact arithmetic operations; termination follows from fixing one vertex
per step. Negative weights would invalidate the comparison OPT<=W.
Checking ran: the specified conditional-expectation construction produced this table.

## compute-domain-filtered-square

Work over F2. Use vertex order (a,b,c,d), edge order (ab,bc,cd,da,ac), and
triangle order (abc,acd). At level two the full edge boundary matrix is

    d1=[[1,0,0,1,1],
        [1,1,0,0,0],
        [0,1,1,0,1],
        [0,0,1,1,0]].

At level one restrict to its first four columns; at zero it has no columns.
The final triangle boundary matrix, introduced columnwise at three and four, is

    d2=[[1,0],[1,0],[0,1],[0,1],[1,1]].

Direct XOR multiplication gives d1*d2=0. The ranks and Bettis are:

| Level | rank d1 | rank d2 | beta0 | beta1 | beta2 |
| --- | --- | --- | --- | --- | --- |
| 0 | 0 | 0 | 4 | 0 | 0 |
| 1 | 3 | 0 | 1 | 1 | 0 |
| 2 | 3 | 0 | 1 | 2 | 0 |
| 3 | 3 | 1 | 1 | 1 | 0 |
| 4 | 3 | 2 | 1 | 0 | 0 |

Let S=ab+bc+cd+da, born at one, and A=ab+bc+ac, newly independent at two.
At three the first triangle kills A, while S is not its boundary. At four,
the second triangle has boundary S+A and therefore kills the surviving S class.
The H1 half-open intervals are [1,4) and [2,3). Under the stated simplex order,
column reduction pairs birth edge ac with triangle abc, and birth edge da with
triangle acd. Pairing bars by triangle appearance without tracking the older
class would give the wrong staggered barcode.

Keeping only the one-skeleton for all levels leaves both cycles alive, giving
[1,infinity) and [2,infinity) for that different truncated filtration. If data
merely stop at level two, those deaths are censored rather than known infinite
deaths of the specified full complex. Checking ran: exact F2 ranks, d1*d2,
and filtered column reduction produced the table and the two requested bars.

## Independent review findings and repairs verified

Three concrete issues were reported to the root agent; this evaluator changed
no guide or registry file. All three fixes were subsequently read and verified:

- In applied-multiscale.md:66-69, the original strain remainder estimate used
  norm(B)^2/2 for any submultiplicative norm. With the induced 1-norm and
  B=[[1,1],[0,0]], norm(B)=1 and norm(B^T B)=2. Current text correctly uses
  norm(B^T)norm(B)/2 and restricts the square specialization to transpose-invariant norms.
- In ode-dynamics-control.md:105-116, the finite-horizon Bellman recursion initially
  lacked gamma>=0. For one state, first-stage cost zero, second-stage choices
  costing zero or one, terminal zero, and gamma=-1, that recursion returns zero
  although the actual optimal discounted cost is -1. Current text states gamma>=0
  and finite real costs, repairing the induction comparison.
- In probability-stochastic.md:106-111, d<R<u initially allowed R=0, for example
  d=-1,R=0,u=1. Discounting then divides by zero. Current text explicitly assumes
  R>0. This finding concerns the stated finite abstract mathematical model.

No additional concrete mathematical or navigation defect was found in the other
reviewed analysis or formalize leaves. This was a bounded review, not a proof of
every statement in those guides. One manually guessed filename,
methods/probability-models.md, failed; the actual entry correctly links
methods/probability-optimization.md, which was then followed successfully.

## Loaded files and external source

Paths below are relative to the repository. The shared contract had already been
loaded earlier in this investigation and was reused without restarting routing.

- skills/math-prove/SKILL.md and methods/construct.md, analysis-geometry.md,
  probability-optimization.md under that skill.
- All thirteen new math-prove references: measure-integration.md,
  functional-operator.md, harmonic-approximation.md, real-complex-asymptotics.md,
  topology-homotopy.md, differential-geometry.md, ode-dynamics-control.md,
  pde-variational.md, probability-stochastic.md, statistics-learning.md,
  optimization-transport.md, random-matrices-deviations.md, applied-multiscale.md.
- skills/math-formalize/references/domain-representations.md,
  elaboration-and-regressions.md, proof-dependencies-and-audit.md.
- skills/math-algorithms/SKILL.md, methods/design.md,
  references/approximation-randomization.md.
- skills/math-compute/SKILL.md, methods/experiment.md,
  references/topology-graph-computation.md.
- Kinnunen's official Sobolev Spaces notes linked above: section 3.6,
  extension domains and Theorem 3.47. Some alternate official PDF fetches failed;
  their search snippets were not used as theorem evidence.

## Commands and execution evidence

Read commands used rtk proxy cat, ls, wc, and rg on the files above. The exact
diagnostics below ran as check.py inside a newly created temporary directory,
using rtk proxy python3 -B -c with a tempfile/subprocess wrapper. The wrapper
used the running interpreter, captured stdout/stderr, propagated the exit status,
and removed its temporary directory. Only standard-library imports were used.

Observed interpreter: Python 3.14.5. Exit status: zero. Output included the sharp
scalar error/residual, exact curvature checks, mean 1 and variance 1/6, transport
primal=dual 8/5, the cut-choice table, and the stated Betti table and H1 bars.
The following source is retained to make those diagnostics reproducible.

```python
from fractions import Fraction as Q
from itertools import product
import sys
print("Python", sys.version.split()[0])
q,b,N=Q(2,5),Q(3),4
u=b/(1-q); uN=sum(q**k*b for k in range(N+1))
r=b-(1-q)*uN
assert r==q**(N+1)*b and u-uN==r/(1-q)==Q(32,625)
print("functional scalar sharp check: error",u-uN,"residual",r)

def add(*ps):
 out={}
 for p in ps:
  for e,c in p.items(): out[e]=out.get(e,Q(0))+c
 return {e:c for e,c in out.items() if c}
def mul(p,r):
 out={}
 for i,a in p.items():
  for j,b in r.items(): out[i+j]=out.get(i+j,Q(0))+a*b
 return {e:c for e,c in out.items() if c}
def scale(c,p): return {e:c*a for e,a in p.items() if c*a}
def dy(p): return {e-1:e*c for e,c in p.items() if e*c}
def partial(i,p): return dy(p) if i==1 else {}
g=[[({-2:Q(1)} if i==j else {}) for j in range(2)] for i in range(2)]
gi=[[({2:Q(1)} if i==j else {}) for j in range(2)] for i in range(2)]
G=[[[{} for j in range(2)] for i in range(2)] for k in range(2)]
for k,i,j in product(range(2),repeat=3):
 for l in range(2):
  G[k][i][j]=add(G[k][i][j],scale(Q(1,2),mul(gi[k][l],add(partial(i,g[j][l]),partial(j,g[i][l]),scale(-1,partial(l,g[i][j]))))))
assert G[0][0][1]==G[0][1][0]==G[1][1][1]=={-1:Q(-1)}
assert G[1][0][0]=={-1:Q(1)}
R=add(partial(0,G[0][1][1]),scale(-1,partial(1,G[0][0][1])))
for m in range(2):
 R=add(R,mul(G[m][1][1],G[0][0][m]),scale(-1,mul(G[m][0][1],G[0][1][m])))
assert R=={-2:Q(-1)}
assert mul(g[0][0],R)==scale(-1,mul(g[0][0],g[1][1]))
print("geometry: exact Laurent Christoffel and curvature contractions pass")

ys=[Q(sum(z),6) for z in product((0,2),repeat=6)]
mean=sum(ys)/len(ys)
var=sum((z-mean)**2 for z in ys)/len(ys)
tail=Q(sum(abs(z-1)>=Q(1,2) for z in ys),len(ys))
assert mean==1 and var==Q(1,6) and tail==Q(7,32) and tail<=Q(2,3)
print("random trace finite-law oracle: mean",mean,"variance",var,"tail",tail)

a=[Q(3,5),Q(2,5)]; bb=[Q(1,5),Q(4,5)]
C=[[0,3],[4,1]]; P=[[Q(1,5),Q(2,5)],[Q(0),Q(2,5)]]
uu=[Q(0),Q(-2)]; vv=[Q(0),Q(3)]
assert [sum(row) for row in P]==a
assert [sum(col) for col in zip(*P)]==bb
assert all(uu[i]+vv[j]<=C[i][j] for i,j in product(range(2),repeat=2))
primal=sum(C[i][j]*P[i][j] for i,j in product(range(2),repeat=2))
dual=sum(x*y for x,y in zip(a,uu))+sum(x*y for x,y in zip(bb,vv))
assert primal==dual==Q(8,5)
print("transport primal=dual",primal)

edges=[("a","b",Q(4)),("b","c",Q(1)),("c","d",Q(3)),("d","a",Q(2)),("a","c",Q(2))]
def ce(fixed):
 return sum(w*(fixed[s]!=fixed[t]) if s in fixed and t in fixed else w/2 for s,t,w in edges)
fixed={}; assert ce(fixed)==6
for v in "abcd":
 left=ce(dict(fixed,**{v:"L"})); right=ce(dict(fixed,**{v:"R"}))
 fixed[v]="L" if left>=right else "R"
 print("cut choice",v,"L",left,"R",right,"choose",fixed[v])
assert fixed==dict(a="L",b="R",c="R",d="L") and ce(fixed)==9

vertices=["a","b","c","d"]; ee=["ab","bc","cd","da","ac"]; tt=["abc","acd"]
d1=[sum(1<<vertices.index(v) for v in e) for e in ee]
d2=[sum(1<<j for j,e in enumerate(ee) if set(e)<=set(t)) for t in tt]
def rank(cols):
 piv={}
 for col in cols:
  while col:
   j=col.bit_length()-1
   if j not in piv: piv[j]=col;break
   col^=piv[j]
 return len(piv)
assert all(not __import__("functools").reduce(int.__xor__,[d1[j] for j in range(5) if col>>j&1],0) for col in d2)
betti=[]
for ne,nt in [(0,0),(4,0),(5,0),(5,1),(5,2)]:
 r1,r2=rank(d1[:ne]),rank(d2[:nt])
 betti.append((4-r1,ne-r1-r2,nt-r2))
assert betti==[(4,0,0),(1,1,0),(1,2,0),(1,1,0),(1,0,0)]
simp=[frozenset(v) for v in vertices+ee+tt]
time=[0]*4+[1]*4+[2,3,4]
reduced={}; pairs=[]
for j,s in enumerate(simp):
 col=sum(1<<i for i,t in enumerate(simp[:j]) if len(t)==len(s)-1 and t<s) if len(s)>1 else 0
 while col:
  pivot=col.bit_length()-1
  if pivot not in reduced:
   reduced[pivot]=col;pairs.append((pivot,j));break
  col^=reduced[pivot]
bars=sorted((time[i],time[j]) for i,j in pairs if len(simp[i])==2)
assert bars==[(1,4),(2,3)]
print("filtered square Bettis",betti,"H1 bars",bars)
print("All exact diagnostics passed; no PDE discretization or proof-assistant run.")
```
