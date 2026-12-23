# `prob` — Differentiable Probabilistic Programming Language (PPL)

`packages/prob` is a Pyro / Gen-inspired **differentiable probabilistic programming language** built directly on LiTorch's PyTorch tensors and autograd. Write generative probabilistic models as ordinary Scheme functions and perform exact-gradient Bayesian inference via **MAP**, **Stochastic Variational Inference (SVI)**, **Hamiltonian Monte Carlo (HMC)**, or **Importance Sampling**.

## Installation

```bash
./lipip install prob
# Or install the full litorch-math bundle:
./lipip install gh:ylecun/litorch-math
```

No native C++ compilation or external system dependencies are required.

## Quick Start

```scheme
(import "prob")

(define obs-y (tensor '(2.8 3.2 2.9 3.1 3.0 2.7 3.3 3.0 2.95 3.05)))

;; Define a Bayesian generative model
(define (bayes-model)
  (let ((mu (sample 'mu (Normal 0.0 2.0))))
    (observe 'y (Normal mu 1.0) obs-y)
    mu))

;; 1. MAP estimation via PyTorch autograd
(define init (make-dict))
(dict-set! init 'mu (tensor 0.0))
(define map-res (map-estimate bayes-model init 250 0.08))
(println "MAP mu:" ((dict-ref map-res 'mu) 'item))

;; 2. Stochastic Variational Inference (reparameterized ELBO + Adam)
(define (bayes-guide)
  (let ((q-loc     (param 'q-loc 0.0))
        (q-log-std (param 'q-log-std 0.0)))
    (sample 'mu (Normal q-loc (exp q-log-std)))))

(define svi (SVI bayes-model bayes-guide 0.05))
(svi.fit! 350 4)
(println "SVI mean:" ((dict-ref (svi.params) 'q-loc) 'item)
         "std:"      (exp ((dict-ref (svi.params) 'q-log-std) 'item)))

;; 3. Hamiltonian Monte Carlo (autograd leapfrog + Metropolis-Hastings)
(define hmc (hmc-sample bayes-model init 250 80 0.12 6))
(println "HMC accept rate:" (dict-ref hmc 'accept-rate))

;; 4. Importance Sampling
(define is-res (importance-sample bayes-model 600))
```

## Distributions (9 Differentiable Classes)

All distributions subclass `Distribution` and support `'sample` (reparameterized where continuous) and `'log-prob`:

| Class | Constructor | Description |
| :--- | :--- | :--- |
| `Normal` | `(Normal loc scale)` | Univariate Gaussian $\mathcal{N}(\mu, \sigma^2)$ |
| `HalfNormal` | `(HalfNormal scale)` | Positive half-Gaussian |
| `LogNormal` | `(LogNormal loc scale)` | Log-normal distribution over $(0, \infty)$ |
| `Laplace` | `(Laplace loc scale)` | Double-exponential / L1 distribution |
| `Uniform` | `(Uniform low high)` | Continuous uniform over $[a, b]$ |
| `Exponential` | `(Exponential rate)` | Exponential distribution with rate $\lambda$ |
| `Bernoulli` | `(Bernoulli probs)` | Binary distribution |
| `Categorical` | `(Categorical probs)` | Discrete categorical distribution |
| `MultivariateNormal` | `(MultivariateNormal loc cov)` | Correlated multivariate Gaussian via Cholesky decomposition |

## Generative Primitives & Inference Engines

### Primitives
- `(sample name dist)` — draws a latent random variable (or replays/scores under a trace or guide).
- `(observe name dist value)` — conditions the model on observed tensor `value` by accumulating its log-likelihood.
- `(factor name log-weight)` — adds an arbitrary differentiable log-potential to the joint log-density.
- `(param name init)` / `(prob-clear-params!)` — registers and clears learnable variational parameters.
- `(prob-trace model-thunk ...)` — executes a model and returns its full execution trace, latent values, and log joint probability.

### Inference API
- `(map-estimate model-thunk init-latents [steps] [lr])` — Maximum A Posteriori optimization via Adam on $-\log p(x, z)$.
- `(SVI model-thunk guide-thunk [lr])` — Stochastic Variational Inference (`svi.step!`, `svi.fit!`, `svi.params`).
- `(hmc-sample model-thunk init-latents [num-samples] [warmup] [step-size] [num-leapfrog])` — Hamiltonian Monte Carlo with PyTorch autograd gradients and Metropolis-Hastings acceptance.
- `(importance-sample model-thunk num-particles)` — Self-normalized importance sampling returning `'samples`, normalized `'weights`, and `'log-z`.

## Examples & Tests

- [prob_demo.scm](../../examples/applied-math/prob_demo.scm) — Bayesian linear regression (MAP, SVI, HMC + posterior predictive uncertainty), robust Laplace regression under outliers, and Bayesian model comparison via Importance Sampling
- [test_prob.scm](../../tests/test_prob.scm) — Conjugate Normal-Normal verification of MAP, SVI, HMC, Importance Sampling, and `MultivariateNormal`

## Documentation

- Repository index: [litorch-math README](../../README.md)
