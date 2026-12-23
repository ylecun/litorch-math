# litorch-math

Applied mathematics, numerical optimization, PDEs, SAT/MaxSAT, combinatorial optimization, graphs, Nevergrad, symbolic regression, differentiable probabilistic programming (PPL), GOFAI, Lean 4 theorem proving, and FAISS vector search packages for LiTorch.

Part of the [LiTorch](https://github.com/ylecun/litorch) package ecosystem.

## Install via `lipip`

```bash
# Install the entire litorch-math bundle:
./lipip install gh:ylecun/litorch-math

# Or install any single package (add --sys-deps for native C++ extensions like faiss):
./lipip install nummath
./lipip install faiss --sys-deps
```

## Included Packages (13)

| Package | Description | Install |
| :--- | :--- | :--- |
| [`nummath`](packages/nummath/README.md) | Applied mathematics & numerical methods (special functions, quadrature, roots, ODE/SDE/Neural ODE, splines, matrix functions, transforms, stats, OT, LP/QP/ADMM) | `./lipip install nummath` |
| [`optim`](packages/optim/README.md) | Numerical & scientific optimization: Strong-Wolfe line search, Nonlinear & Linear CG (PR+/FR/HS/DY/HZ), BFGS, L-BFGS, Hessian-Free Newton-CG, Barzilai-Borwein, Nelder-Mead, and `minimize` | `./lipip install optim` |
| [`pde`](packages/pde/README.md) | Multi-paradigm PDE solving suite (Spectral/FFT, Geometric Multigrid, ADI heat, MUSCL-TVD Finite Volume & HLL Euler, 2D FEM, Quantum Split-Step, PINNs) | `./lipip install pde` |
| [`sat`](packages/sat/README.md) | Industrial-style CDCL SAT solver, Core-Guided Weighted Partial MaxSAT, WalkSAT/ProbSAT & PyTorch parallel SLS, Tseitin & cardinality encodings | `./lipip install sat` |
| [`combopt`](packages/combopt/README.md) | Combinatorial optimization suite: Branch-and-Cut MILP, PyTorch-accelerated QUBO/Ising & Goemans–Williamson SDP, TSP, Algorithm X, metaheuristics | `./lipip install combopt` |
| [`graph`](packages/graph/README.md) | NetworkX-style `Graph`/`DiGraph` library with classic algorithms, PyTorch spectral/GNN bridges, and plotting helpers | `./lipip install graph` |
| [`nevergrad`](packages/nevergrad/README.md) | Meta Nevergrad-style gradient-free (zeroth-order / black-box) optimization: Ask-and-Tell API, 15 algorithms (`NGOpt`, `CMA`, `TwoPointsDE`, `PSO`, `SPSA`, `BO`), BBOB benchmarks | `./lipip install nevergrad` |
| [`symreg`](packages/symreg/README.md) | Homoiconic symbolic regression: PySR-style Evolutionary GP + PyTorch autograd, SINDy sparse ODE discovery, and Differentiable Equation Learner (EQL) | `./lipip install symreg` |
| [`prob`](packages/prob/README.md) | Differentiable probabilistic programming language (PPL): 9 distributions, MAP, SVI, HMC, and Importance Sampling on PyTorch autograd | `./lipip install prob` |
| [`gofai`](packages/gofai/README.md) | Symbolic & neuro-symbolic inference engine: Robinson unification, Prolog backward chaining, MYCIN forward chaining, differentiable soft-logic, CSP, STRIPS, Frames | `./lipip install gofai` |
| [`lean`](packages/lean/README.md) | Persistent Lean 4.x interactive tactic JSON-RPC server bridge with $O(1)$ branching immutable proof states and Best-First search | `./lipip install lean` |
| [`proof_world_model`](packages/proof_world_model/README.md) | JEPA action-conditioned Proof World Model, CWM proof tracing, and latent-space planning for Lean 4 theorem proving | `./lipip install proof_world_model` |
| [`faiss`](packages/faiss/README.md) | Native C++17 Meta FAISS 1.14+ vector similarity search (Flat, IVF, SQ8, PQ, HNSW) & K-Means clustering with direct PyTorch Tensor I/O | `./lipip install faiss --sys-deps` |

## Running Tests

After installing into LiTorch (`./lipip install gh:ylecun/litorch-math`), run any test script with:

```bash
./litorch tests/test_<pkg>.scm
```

## License

Apache License 2.0 — see [LICENSE](LICENSE).
