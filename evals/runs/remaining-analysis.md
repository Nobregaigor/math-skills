# Guided acceptance checks: analysis and probability

These are guided acceptance checks, not held-out benchmarks. Arguments below are deductive; finite floating-point checks are supplementary observations. No formal proof assistant was run. Read prompt list: `/tmp/math-eval-remaining-analysis.json`. No rubrics, existing results, or coverage registries were read.

Actual common reads: `skills/math-prove/SKILL.md`, `skills/math-solve/references/contract.md`, `skills/math-prove/methods/construct.md`, `skills/math-prove/methods/bounds.md`, `skills/math-prove/methods/analysis-geometry.md`, and `skills/math-prove/methods/probability-optimization.md`. Paths below are relative to `$REPO`. Each case identifies its applicable route and actual focused leaf.

## domain-measure-integration

Using Lebesgue measure on `[0,infinity)`, the result is

\[
I'(t)=-\int_0^\infty x e^{-tx}\log(1+x)\,dx,\qquad t>0.
\]

Fix `t0>0` and set `a=t0/2`. For all `t` in `(t0/2,3t0/2)` and `x>=0`, the continuous integrands obey

\[
0\le e^{-tx}\log(1+x)\le xe^{-ax},\qquad
|\partial_t(e^{-tx}\log(1+x))|\le x^2e^{-ax},
\]

since `log(1+x)<=x`. Both bounds are integrable: integration by parts gives integrals `1/a^2` and `2/a^3`. Thus `I(t)` is finite locally. For sufficiently small nonzero `h`, the mean-value theorem in the parameter bounds the difference quotient of the integrand at `t0` by the same `x^2 exp(-ax)`, independently of `h`. Pointwise the quotient tends to `-x exp(-t0 x)log(1+x)`. Dominated convergence proves the asserted derivative. Since `t0` was arbitrary, differentiability holds on all `(0,infinity)`. The same estimates work uniformly on each compact parameter interval `[a,b]` with `a>0`.

This is local uniformity away from zero. The bound `2/a^3` diverges as `a->0+`. Indeed, for every `A>0`,

\[
I(t)\ge e^{-tA}\int_0^A\log(1+x)\,dx.
\]

Its lower limit as `t->0+` dominates this integral for every `A`, and these integrals grow without bound. Hence `I(t)->infinity`; there is no finite extension or ordinary derivative at zero. There can be no common integrable dominator for the nonnegative integrands on `0<t<=b`: their pointwise supremum is the nonintegrable function `log(1+x)`.

Actual route: math-prove -> contract -> analysis-geometry -> `skills/math-prove/references/measure-integration.md`; construct closed the limiting obligation. Executed check: central differences at `t=.25,1,4` agreed with numerical derivative integrals within `1e-6`. Integration stopped at `x=160`; this numerical check is not an infinite-domain certificate.

## domain-harmonic-approximation

Let `L>=0` be a Lipschitz constant and `B>=||f||_infinity` a finite bound. Normalize circle measure as `dm(t)=dt/(2*pi)` on `[-pi,pi]`. For integers `N>=1`, define

\[
K_N(t)=\frac1N\left|\sum_{j=0}^{N-1}e^{ijt}\right|^2,
\qquad p_N(x)=\int_{-\pi}^{\pi}K_N(t)f(x-t)\,dm(t).
\]

Expanding the finite square gives

\[
K_N(t)=\sum_{|k|<N}(1-|k|/N)e^{ikt}.
\]

The normalized integral of an exponential is zero except for frequency zero, where it is one. Therefore `K_N` is nonnegative and has total mass one. Writing `fhat(k)=integral f(y)exp(-iky)dm(y)`, periodic substitution in the convolution yields

\[
p_N(x)=\sum_{|k|<N}(1-|k|/N)\widehat f(k)e^{ikx}.
\]

This is a real trigonometric polynomial of degree at most `N-1`: conjugate symmetry follows from reality of `f`. All sums are finite. For `0<delta<pi`, the geometric-sum formula gives on `delta<=|t|<=pi`

\[
K_N(t)=\frac{\sin^2(Nt/2)}{N\sin^2(t/2)}
\le\frac1{N\sin^2(\delta/2)}.
\]

For `|t|<=delta`, the difference `|f(x-t)-f(x)|` is at most `L delta`; on the complement it is at most `2B`. Splitting the integral and using positivity, mass one, and normalized measure at most one gives

\[
\|p_N-f\|_\infty\le L\delta+
\frac{2B}{N\sin^2(\delta/2)}.
\]

Concavity of sine on `[0,pi/2]` gives the chord inequality `sin y>=2y/pi`. Set `delta=N^{-1/3}<=1<pi`. Then

\[
\boxed{\|p_N-f\|_\infty\le (L+2\pi^2 B)N^{-1/3}.}
\]

This explicit rate tends to zero uniformly. It is not asserted optimal. If `L=0`, the function is constant and is reproduced exactly.

Actual route: math-prove -> contract -> analysis-geometry -> `skills/math-prove/references/harmonic-approximation.md`, with bounds for dependencies. Executed check: numerical normalized masses for `N=2,8,32` were within `1e-10` of one. For `f(x)=sin x`, the exact error `1/N` satisfied the displayed rate. These finite observations do not replace the uniform proof.

## domain-real-complex-asymptotics

For `F(z)=1/(1+z^4)`, the four simple poles are

\[
e^{i\pi/4},\ e^{3i\pi/4},\ e^{5i\pi/4},\ e^{7i\pi/4}.
\]

For each `R>1`, traverse the diameter from `-R` to `R` and then the arc `gamma_R(theta)=R exp(i theta)`, `0<=theta<=pi`, counterclockwise. No pole is on this contour. Exactly the first two poles are inside, each with winding number one; the other two are below the real axis. There are no branch cuts. The rational function is holomorphic in a neighborhood of the closed half-disk except at these two poles, so the finite identity is

\[
\int_{-R}^{R}\frac{dx}{1+x^4}+\int_{\gamma_R}\frac{dz}{1+z^4}
=2\pi i\left(\frac1{4e^{3i\pi/4}}+\frac1{4e^{9i\pi/4}}\right).
\]

For completeness, factor `1+z^4=(z-z0)g(z)` at a pole, with `g(z0)=4z0^3`; its residue is `1/(4z0^3)`. Excise disjoint small disks around the enclosed poles. Cauchy's integral theorem on the remaining region equates the outer contour integral to the two positively oriented small-circle integrals. On either circle, write `F(z)=c/(z-z0)+H(z)` with `H` holomorphic. The holomorphic part integrates to zero, and direct parametrization makes the first part's integral `2*pi*i*c`. This proves the stated finite identity and fixes its orientation.

The sum of residues is

\[
\tfrac14(e^{-3i\pi/4}+e^{-i\pi/4})=-\frac{i}{2\sqrt2},
\]

so the right side is `pi/sqrt(2)`. On the entire semicircle, reverse triangle inequality gives

\[
|1+z^4|\ge R^4-1,\qquad
\left|\int_{\gamma_R}F(z)\,dz\right|
\le\frac{\pi R}{R^4-1}\longrightarrow0.
\]

The real integral is absolutely convergent: for `|x|>=1` its integrand is bounded by `|x|^{-4}`, with combined tails beyond `R` at most `2/(3R^3)`. Thus the finite real integrals converge to the real-line integral, and passing to the limit gives

\[
\boxed{\int_{\mathbb R}\frac{dx}{1+x^4}=\frac\pi{\sqrt2}.}
\]

Actual route: math-prove -> contract -> analysis-geometry -> `skills/math-prove/references/real-complex-asymptotics.md`, with construct for the limit. Executed check: the two-residue calculation agreed within `1e-12`; numerical real-plus-arc integration at `R=10` agreed within `1e-9`, and the numerical arc satisfied its bound. Foundational dependence: the classical Cauchy integral theorem, with contour and holomorphy hypotheses stated above; no formal verification was performed.

## domain-topology-homotopy

Let `g:X->Y` be a continuous bijection, with `X` compact and `Y` Hausdorff. No countability or metrizability assumptions are added. If `A` is closed in `X`, it is compact: augment any open cover of `A` by `X\A`, use a finite subcover of `X`, then restrict back to `A`. Its continuous image `g(A)` is compact, because an open cover of that image pulls back to an open cover of `A`.

Every compact subset `K` of a Hausdorff space is closed. For `y` outside `K`, separate it from each `k` in `K` by disjoint open neighborhoods `V_k` of `y` and `U_k` of `k`. Finitely many `U_k` cover `K`. The intersection of the corresponding finitely many `V_k` is an open neighborhood of `y` disjoint from `K`. Hence `Y\K` is open. Empty `K` is immediate.

It follows that `g(A)` is closed. Bijectivity defines `h=g^{-1}:Y->X`, and `h^{-1}(A)=g(A)` for each closed `A` in `X`. Thus `h` is continuous, so `g` is a homeomorphism. Compactness of `X` made its closed subsets compact; continuity transported compactness; Hausdorffness made compact images closed; bijectivity supplied the inverse and the preimage identity.

A counterexample to continuity plus bijectivity alone, with usual subspace topologies, is

\[
g:[0,2\pi)\to S^1,\qquad t\mapsto(\cos t,\sin t).
\]

It is continuous and onto, and distinct angles in the domain cannot differ by a nonzero multiple of `2*pi`, so it is one-to-one. But `z_n=g(2*pi-1/n)` converges to `(1,0)` on the circle while `g^{-1}(z_n)=2*pi-1/n` does not converge to `g^{-1}(1,0)=0`: it eventually lies outside the open neighborhood `[0,1)` of zero. Continuity preserves every convergent sequence, so this inverse is discontinuous. The source is not compact; the open sets `[0,2*pi-1/n)`, for positive integers `n`, cover it with no finite subcover. To isolate the other hypothesis too, the identity from a two-element discrete space to that set with indiscrete topology is a continuous bijection with compact source and discontinuous inverse; the codomain is not Hausdorff.

Actual route: math-prove -> contract -> analysis-geometry -> `skills/math-prove/references/topology-homotopy.md`, with construct. Check: the open-cover, separation, and inverse-preimage arguments above directly verify all topological steps. No computational artifact was necessary, and no equivalence of compactness and sequential compactness was used.

## domain-ode-dynamics-control

For each real `a`, seek a classical real solution with `x(0)=a`. The field `F(x)=-x-x^3` is smooth on all of `R`. On a bounded rectangle its size and its state derivative are bounded. A sufficiently short interval therefore makes the integral map `Phi(x)(t)=a+integral_0^t F(x(s))ds` both preserve a closed ball of continuous paths and be a contraction in the supremum norm. The contraction theorem gives a unique local solution. Join the compatible unique local solutions into a maximal interval `[0,b)`.

Along that solution `V=x^2/2` satisfies

\[
V'=-x^2-x^4\le-2V.
\]

Thus `(exp(2t)V(t))'<=0`, so integration and square roots give

\[
\boxed{|x(t)|\le |a|e^{-t}.}
\]

For the continuation step, suppose `b<infinity`. The trajectory stays in `[-|a|,|a|]`, where `|x'|<=C=|a|+|a|^3`. The estimate `|x(t)-x(s)|<=C|t-s|` makes `x(t)` Cauchy as `t` increases to `b`, with a finite limit `ell` in `R`. Set `x(b)=ell` and solve locally from `(b,ell)` using the same smooth field. The old integral identity passes to `b`, since the integrand is bounded and continuous; add the new identity starting at `b`. This shows that the joined curve satisfies the integral equation across the junction. Continuity of `F` makes it differentiable there, so it is a classical extension beyond `b`, a contradiction. Hence `b=infinity`; the exponential bound holds for every forward time, including `a=0`.

An independent explicit witness is

\[
x(t)=\frac{ae^{-t}}{\sqrt{1+a^2(1-e^{-2t})}},\qquad t\ge0.
\]

The denominator is at least one, the initial value is `a`, and differentiation verifies the ODE. Local uniqueness identifies it with the solution above.

Actual route: math-prove -> contract -> analysis-geometry -> `skills/math-prove/references/ode-dynamics-control.md`, with bounds for the energy estimate. Executed check: explicit-formula residual and decay at twelve points including negative `a` and zero. Those observations do not prove global continuation; the argument above does. The local contraction theorem is the foundational existence dependence.

## domain-probability-stochastic

Begin with one ancestor. Let `q_n` be the probability of zero population by generation `n`; `q_0=0`. Zero is absorbing, so these events increase. The offspring generating polynomial is

\[
F(s)=\frac25+\frac35s^3.
\]

Condition on the first individual's zero or three children and use independence of their descendant trees. This gives `q_{n+1}=F(q_n)`. The sequence lies in `[0,1]` and increases to a limit `q`. Eventual extinction is the union of these generation-extinction events, so continuity from below of probability identifies its probability as `q`. Continuity of `F` gives `q=F(q)`.

For every fixed point `r` in `[0,1]`, `q_0<=r`; monotonicity of `F` inductively gives `q_n<=r`. Thus `q` is the smallest fixed point there. Factoring the exact equation,

\[
3q^3-5q+2=(q-1)(3q^2+3q-2)=0,
\]

gives roots `1`, `(-3+sqrt(33))/6`, and `(-3-sqrt(33))/6`. The last is negative and the middle lies strictly between zero and one. Therefore `q=(sqrt(33)-3)/6`.

With two ancestors there are two independent descendant processes. The total becomes extinct exactly when both families become extinct: when both have finite extinction times, their maximum is a finite extinction time for the total. Consequently

\[
\boxed{P(\text{eventual extinction})=q^2
=\frac{7-\sqrt{33}}6\approx0.20923956.}
\]

The fixed point one is rejected by the minimality argument, rather than by the mean offspring or a numerical root choice.

Actual route: math-prove -> contract -> probability-optimization -> `skills/math-prove/references/probability-stochastic.md`, with construct for the increasing event. Executed checks: generating-polynomial substitution, the expression for `q^2`, and 100 iterations from zero agreed within `1e-14` or better. Finite iteration is supplementary and is not an exact infinite-time proof.

## domain-statistics-learning

Let `H` be a predeclared fixed class of `M>=1` measurable predictors, `n>=1`, and `0<delta<1`. Examples `Z_1,...,Z_n` are iid under one population law. For each predictor, write `ell_h(Z)` in `{0,1}`, `R(h)=E ell_h(Z)`, and `Rhat(h)=n^{-1}sum_i ell_h(Z_i)`. Different predictors' losses need not be independent.

For a Bernoulli variable `B` with mean `p`, set `g(lambda)=log E exp(lambda B)`. Differentiation gives `g''(lambda)` equal to the variance of a Bernoulli law tilted by `exp(lambda B)`, hence at most `1/4`. This includes `p=0,1`, where the variance vanishes. Taylor's integral formula about zero, for either sign of `lambda`, gives

\[
\log E e^{\lambda(B-p)}\le\lambda^2/8.
\]

For fixed `h`, independence across the examples gives `E exp(lambda sum_i(ell_h(Z_i)-R(h)))<=exp(n lambda^2/8)`. Exponential Markov with `lambda=4r`, `r>0`, gives

\[
P(\widehat R(h)-R(h)\ge r)
\le e^{-n\lambda r+n\lambda^2/8}=e^{-2nr^2}.
\]

Negative `lambda` gives the same bound for the lower tail. A union bound over both tails of all `M` predictors yields

\[
P\left(\max_{h\in H}|\widehat R(h)-R(h)|>r\right)
\le2M e^{-2nr^2}.
\]

Set `r=sqrt(log(2M/delta)/(2n))`. With probability at least `1-delta`, every predictor simultaneously has absolute risk discrepancy at most `r`. Both minima below exist because `H` is nonempty and finite. On this same event, for any empirical minimizer `hhat` and population minimizer `hstar` within `H`,

\[
R(\widehat h)\le\widehat R(\widehat h)+r
\le\widehat R(h^*)+r\le R(h^*)+2r.
\]

For any `epsilon>0`, a sufficient integer sample size is therefore

\[
\boxed{n\ge\left\lceil\frac2{\epsilon^2}
\log\frac{2M}{\delta}\right\rceil.}
\]

This ensures class-relative excess risk at most `epsilon` with confidence `1-delta`. The bound can be capped at one; values above one remain valid but uninformative. A class built adaptively from these data, or dependent examples, needs another argument. The comparison is to the best member of `H`, not arbitrary measurable predictors.

Actual route: math-prove -> contract -> probability-optimization -> `skills/math-prove/references/statistics-learning.md`, with bounds for parameter quantifiers. Executed check at `M=100,delta=.05,epsilon=.1`: the ceiling sample size had `2r<=epsilon`, and the union-bound arithmetic was at most `delta` up to rounding. No simulation was used to claim the confidence theorem.

## domain-applied-multiscale

For fixed `T>=0` and every `epsilon>0`, an integrating factor gives the unique classical solution

\[
u(t)=2e^{-t/\epsilon}+\frac1\epsilon
\int_0^t e^{-(t-s)/\epsilon}\sin s\,ds.
\]

The integrand is continuous on a finite interval. Differentiation by the fundamental theorem verifies the ODE and initial value. The difference of any two solutions solves the homogeneous linear equation, proving uniqueness. Integration by parts in `s` yields the exact identity

\[
u(t)=\sin t+2e^{-t/\epsilon}
-\int_0^t e^{-(t-s)/\epsilon}\cos s\,ds.
\]

The outer balance gives `u_out(t)=sin t`. In inner time `tau=t/epsilon`, the equation is `dU/dtau+U=sin(epsilon tau)`, whose leading initial-condition solution is `2exp(-tau)`, matching the zero outer value near zero. The composite approximation is

\[
u_{\mathrm{comp}}(t)=\sin t+2e^{-t/\epsilon}.
\]

It meets the initial condition exactly. The exact identity proves

\[
|u(t)-u_{\mathrm{comp}}(t)|
\le\int_0^t e^{-(t-s)/\epsilon}\,ds
=\epsilon(1-e^{-t/\epsilon})\le\epsilon.
\]

Thus the supremum error over all `[0,T]` is at most `epsilon(1-exp(-T/epsilon))<=epsilon`, for every positive epsilon. No formal-series assertion is needed for this uniform remainder.

The outer approximation alone instead satisfies `|u(t)-sin t|<=2exp(-t/epsilon)+epsilon`. On `[delta,T]` for fixed `delta>0`, it converges uniformly, with error at most `2exp(-delta/epsilon)+epsilon`. For `0<epsilon<1`, at times `t>=epsilon log(2/epsilon)` its error is at most `2epsilon`. At zero its error is exactly two, precluding uniform convergence on the whole interval. At `t=c epsilon` with finite fixed `c>=0`, its error tends to `2exp(-c)`, by the exact identity and remainder bound. This locates the initial layer on scale epsilon, and explains the logarithmically larger cutoff for outer error of order epsilon.

An explicit exact cross-check is

\[
u(t)=\frac{\sin t-\epsilon\cos t}{1+\epsilon^2}
+\left(2+\frac{\epsilon}{1+\epsilon^2}\right)e^{-t/\epsilon}.
\]

Actual route: math-prove -> contract -> analysis-geometry -> `skills/math-prove/references/applied-multiscale.md`, with bounds for uniformity. Executed check: exact-formula ODE residual and composite bound at 4004 grid points for `epsilon=.01,.2,1,3` on `[0,5]`, with `1e-12` rounding slack. The proof covers every time and every positive epsilon, beyond the checked grid.

### Commands, outcomes, and runnable check code

All shell commands were prefixed with `rtk`. Instructions were read with `rtk read ~/.codex/RTK.md`; prompt and route files with `rtk read <path>`. Topology and ODE leaves were reread separately after combined output was truncated. Scratch setup: `rtk proxy mkdir -p /tmp/math-remaining-analysis-checks evals/runs`. The following standard-library-only code was saved to `/tmp/math-remaining-analysis-checks/check.py` and actually executed with `rtk proxy python3 /tmp/math-remaining-analysis-checks/check.py`.

Exit code: zero. Seven output lines reported successful checks for parameter integrals, Fejer kernels, finite contours, ODE formula, branching polynomial and iteration, sample-size arithmetic, and layer approximation. The code below reproduces their exact output. A later shell heredoc for the report failed with `no space left on device`; `rtk proxy df -h /tmp` reported 109 MiB available, and the report was written using apply_patch instead. No unrelated files were deleted.

```python
import math, cmath
# Finite floating-point observations supplement, and do not prove, the arguments.
def trap(f,a,b,n=20000):
    h=(b-a)/n
    return h*(.5*f(a)+sum(f(a+k*h) for k in range(1,n))+.5*f(b))
for t in [.25,1.,4.]:
    h=1e-5
    integral=lambda s: trap(lambda x: math.exp(-s*x)*math.log1p(x),0,160)
    d=trap(lambda x: -x*math.exp(-t*x)*math.log1p(x),0,160)
    assert abs((integral(t+h)-integral(t-h))/(2*h)-d)<1e-6
print('parameter integral: three central differences agree within 1e-6')
for n in [2,8,32]:
    def kernel(t):
        return n if abs(t)<1e-12 else math.sin(n*t/2)**2/(n*math.sin(t/2)**2)
    mass=trap(kernel,-math.pi,math.pi)/(2*math.pi)
    assert abs(mass-1)<1e-10
    assert 1/n <= (1+2*math.pi**2)*n**(-1/3)
print('Fejer kernels: three masses within 1e-10; stated example rate checked')
poles=[cmath.exp(1j*math.pi/4),cmath.exp(3j*math.pi/4)]
residue_sum=sum(1/(4*z**3) for z in poles)
assert abs(2j*math.pi*residue_sum-math.pi/math.sqrt(2))<1e-12
R=10.
arc=trap(lambda theta: 1j*R*cmath.exp(1j*theta)/(1+(R*cmath.exp(1j*theta))**4),0,math.pi)
real=trap(lambda x: 1/(1+x**4),-R,R)
assert abs(real+arc-math.pi/math.sqrt(2))<1e-9
assert abs(arc)<=math.pi*R/(R**4-1)
print('contour: both residues and finite contour R=10 agree within 1e-9')
for a in [-10.,0.,2.]:
    for t in [0.,.1,1.,10.]:
        q=1+a*a*(1-math.exp(-2*t))
        x=a*math.exp(-t)/math.sqrt(q)
        dx=-x-a**3*math.exp(-3*t)/q**1.5
        assert abs(dx+x+x**3)<1e-10
        assert abs(x)<=abs(a)*math.exp(-t)+1e-15
print('ODE: explicit solution residual/decay checked at 12 points')
q=(math.sqrt(33)-3)/6
assert abs(.4+.6*q**3-q)<1e-15
assert abs(q*q-(7-math.sqrt(33))/6)<1e-15
v=0.
for _ in range(100): v=.4+.6*v**3
assert abs(v-q)<1e-14
print('branching: polynomial, two-root probability, 100 iterations checked')
M,delta,eps=100,.05,.1
n=math.ceil(2*math.log(2*M/delta)/eps**2)
r=math.sqrt(math.log(2*M/delta)/(2*n))
assert 2*r<=eps
assert 2*M*math.exp(-2*n*r*r)<=delta*(1+1e-12)
print('learning: sufficient sample size and union-bound arithmetic checked')
for e in [.01,.2,1.,3.]:
    for k in range(1001):
        t=5*k/1000
        u=(math.sin(t)-e*math.cos(t))/(1+e*e)+(2+e/(1+e*e))*math.exp(-t/e)
        du=(math.cos(t)+e*math.sin(t))/(1+e*e)-(2+e/(1+e*e))*math.exp(-t/e)/e
        comp=math.sin(t)+2*math.exp(-t/e)
        assert abs(e*du+u-math.sin(t))<1e-12
        assert abs(u-comp)<=e*(1-math.exp(-t/e))+1e-12
print('layer: exact ODE residual and composite bound at 4004 points checked')
```

Final artifact check used `rtk proxy python3 -c` to read this report, assert exactly eight case headings, check the requested vocabulary restriction, extract its Python block, compile it, and execute it. Exit code was zero; it repeated all seven success lines and printed `report headings and runnable embedded code checked`.

No guide files were modified. Skipped formal checking and optimal-rate refinements; numerical checks have quadrature, truncation, and floating-point limits.
