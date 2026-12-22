# litorch-math

Applied mathematics, PDEs, SAT/MaxSAT, combinatorial optimization, graphs, Nevergrad, symbolic regression, PPL, GOFAI, Lean 4, FAISS, and LLM runtime packages for LiTorch.

Part of the [LiTorch](https://github.com/ylecun/litorch) package ecosystem.

## Install via `lipip`

```bash
# Install the entire litorch-math bundle:
./lipip install gh:ylecun/litorch-math

# Or install any single package (with optional --sys-deps for native C++ extensions):
./lipip install nummath --sys-deps
```

## Included Packages (13)

- `packages/nummath` — `./lipip install nummath`
- `packages/pde` — `./lipip install pde`
- `packages/sat` — `./lipip install sat`
- `packages/combopt` — `./lipip install combopt`
- `packages/graph` — `./lipip install graph`
- `packages/nevergrad` — `./lipip install nevergrad`
- `packages/symreg` — `./lipip install symreg`
- `packages/prob` — `./lipip install prob`
- `packages/gofai` — `./lipip install gofai`
- `packages/lean` — `./lipip install lean`
- `packages/proof_world_model` — `./lipip install proof_world_model`
- `packages/faiss` — `./lipip install faiss`
- `packages/llm` — `./lipip install llm`

## Running Tests

After installing into LiTorch (`./lipip install gh:ylecun/litorch-math`), run any test script with `litorch tests/test_<pkg>.scm`.

## License

Apache License 2.0 — see [LICENSE](LICENSE).
