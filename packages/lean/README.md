# Persistent Lean 4 Interactive Tactic Bridge (`packages/lean`)

`packages/lean` connects LiTorch to a persistent **Lean 4.x tactic JSON-RPC server** (`build/lean_tactic_server`) over a sub-millisecond POSIX pipe for formal theorem proving, proof-state trajectory collection, and guided proof search.

Every `ProofState` is an **immutable snapshot** of Lean's `(Core.State, Meta.State, Term.State, goals)`, enabling $O(1)$ branching and backtracking with full kernel checking (`Meta.check` + rejection of `sorry` and unassigned metavariables).

---

## Installation & Setup

```bash
./lipip install lean
# Or install the entire litorch-math bundle:
./lipip install gh:ylecun/litorch-math
```

`build.sh` builds/installs Lean 4 (self-contained in `.opt/elan`, or automatically reuses an existing system / `~/.elan` installation) and compiles the native Lean 4 tactic JSON-RPC server (`build/lean_tactic_server`).

---

## Quick Start: Interactive Lean 4 Proof MDP

```scheme
(import "lean")

(define L  (LeanServer))
(println "Lean version:" (L 'ping))

(define s0 (L 'start "∀ a b : Nat, a + b = b + a"))
(define s1 (s0 'step "intro a b"))

;; Branch freely from the exact same immutable `s1` state handle:
(define s2a (s1 'step "exact Nat.add_comm a b"))
(define s2b (s1 'step "omega"))

(println "Solved?" (s2a 'solved?) "| Proof:" (s2a 'tactic-history))
(L 'close!)
```

---

## Core API (`packages/lean`)

- `(LeanServer ['binary path] ['elan-home dir])` — spawns the persistent Lean 4 tactic server.
  - `(L 'ping)`, `(L 'start goal-str)`, `(L 'tactic state tactic-str)`, `(L 'clear!)`, `(L 'close!)`.
- `ProofState` methods: `'goals`, `'goal-text`, `'num-goals`, `'solved?`, `'valid?`, `'error`, `'depth`, `'step`, `'tactic-history`.
- `(lean-transition->jsonl episode step s0 tactic s1)` — formats kernel-verified transitions `(state_t, tactic, state_t1, valid, solved, num_goals)` into CWM-style JSONL.
- `(lean-best-first-search server goal tactics scorer ['max-expansions 48] ['max-depth 6] ['on-transition fn])` — Best-First proof search guided by any heuristic or neural world-model scorer (see [`packages/proof_world_model`](../proof_world_model/README.md)).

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

← Back to [litorch-math README](../../README.md) · Companion package: [`proof_world_model`](../proof_world_model/README.md)
