# JEPA Action-Conditioned Proof World Model (`packages/proof_world_model`)

`packages/proof_world_model` implements a **JEPA-style Action-Conditioned Proof World Model** (`ProofWorldModel`, a `Module` subclass in `lib/nnlib`) trained directly on kernel-verified Lean 4 tactic transitions `(state_t, tactic_t -> state_{t+1}, valid, solved)` from [`packages/lean`](../lean/README.md).

During proof search on **unseen theorems**, `(pwm 'score-action goal-text tactic)` imagines the next proof state $\hat{z}_{t+1}$ in latent space and ranks candidate tactics **before** calling Lean's kernel.

---

## Installation

```bash
./lipip install proof_world_model
# Or install the entire litorch-math bundle:
./lipip install gh:ylecun/litorch-math
```

**Dependencies:** [`lean`](../lean/README.md) (automatically resolved by `lipip`).

---

## Architecture

`ProofWorldModel` learns proof-state transition dynamics in latent space:

- **Tokenizer (`ProofTokenizer`):** symbol-aware tokenizer for Lean 4 goal states and tactics.
- **Online State Encoder (`ProofTextEncoder`):** $E_\theta(s_t) \to z_t \in \mathbb{R}^D$ (token embedding + mean/max pool + LayerNorm MLP).
- **EMA Target Encoder:** $\bar{E}_{\bar{\theta}}(s_{t+1}) \to z_{t+1}^{\text{tgt}}$ (stop-grad JEPA target, prevents collapse).
- **Action Encoder:** $A_\theta(a_t) \to u_t \in \mathbb{R}^D$.
- **Residual Latent Dynamics Predictor:** $P_\theta(z_t, u_t) \to \hat{z}_{t+1} = z_t + \text{MLP}([z_t, u_t])$.
- **World-Model Heads:** tactic validity $P(\text{valid} \mid z_t, u_t)$, QED probability $P(\text{solved} \mid z_t, u_t)$, and proof energy / distance-to-QED $E(\hat{z}_{t+1}) \ge 0$.
- **Loss:** masked JEPA latent prediction MSE + VICReg variance anti-collapse regularizer + validity BCE + QED BCE + proof-energy MSE.

---

## Quick Start

```scheme
(import "proof_world_model")

(define L (LeanServer))

;; Create a JEPA ProofWorldModel (embed-dim, latent-dim, hidden, ema-tau)
(define pwm (ProofWorldModel 48 36 10 0.95))

;; Train on collected Lean 4 kernel transition dicts:
;;   #dict('state-t ... 'tactic ... 'state-t1 ... 'valid? ... 'solved? ...)
(define losses (pwm 'train-transitions! transitions 'epochs 90 'lr 0.01))

;; Guide Best-First Lean 4 search on an unseen theorem via latent-space planning:
(define res
  (lean-best-first-search L "∀ a b : Nat, a + b + 1 = b + a + 1"
                          '("intro a b" "omega" "simp" "rfl")
                          (lambda (st tac)
                            (- (pwm 'score-action (st 'goal-text) tac)
                               (* 0.15 (st 'depth))))
                          'max-expansions 60 'max-depth 6))
(L 'close!)
```

### Key `ProofWorldModel` Methods
- `(pwm 'train-transitions! transitions 'epochs N 'lr alpha)` — trains encoders, latent dynamics predictor, and world-model heads with EMA target updates.
- `(pwm 'score-action goal-text tactic)` — imagines $\hat{z}_{t+1}$ and returns a scalar priority score combining predicted validity, QED probability, and latent energy.
- `(pwm 'num-parameters)` — reports total trainable parameter count.

---

## Demo & Automated Tests

```bash
# Run automated Lean 4 bridge + Proof World Model tests:
./litorch tests/test_lean.scm

# Run end-to-end collection -> JEPA Proof World Model training -> held-out theorem evaluation:
./litorch examples/proof_world_model_demo.scm
```

- Demo: [examples/proof_world_model_demo.scm](../../examples/proof_world_model_demo.scm)
- Tests: [tests/test_lean.scm](../../tests/test_lean.scm)

---

← Back to [litorch-math README](../../README.md) · Companion package: [`lean`](../lean/README.md)
