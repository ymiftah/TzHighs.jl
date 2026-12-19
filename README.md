# TzHighs.jl

Unregistered testing fork of [HiGHS.jl](https://github.com/jump-dev/HiGHS.jl) (`v1.29.1`) backed by [`TZ_HiGHS_jll`](https://github.com/ymiftah/TZ_HiGHS_jll.jl), which packages [`transition-zero/TZ-HiGHS`](https://github.com/transition-zero/TZ-HiGHS) (`v1.0.1`, based on HiGHS `1.16.1`).

Because `TzHighs.jl` uses its own package name, module (`TzHighs`), UUID, and JLL (`TZ_HiGHS_jll`), it can be installed and used **side-by-side with official `HiGHS.jl`** in the same Julia environment and session.

## Installation

```julia
using Pkg
Pkg.add(url = "https://github.com/ymiftah/TZ_HiGHS_jll.jl")
Pkg.add(url = "https://github.com/ymiftah/TzHighs.jl")
```

## Usage

With JuMP:

```julia
using JuMP, TzHighs

model = Model(TzHighs.Optimizer)
set_attribute(model, "solver", "hipo")
```

With MathOptInterface:

```julia
import MathOptInterface as MOI
import TzHighs

model = TzHighs.Optimizer()
MOI.set(model, MOI.RawOptimizerAttribute("solver"), "hipo")
```

### BLAS threading note

`TZ_HiGHS_jll` links against `libblastrampoline_jll` (matching upstream `HiGHS_jll`). When benchmarking HiPO, TZ-HiGHS's `HIPO_USES_OPENBLAS` compile-time guard is not enabled for `libblastrampoline`, so set `OPENBLAS_NUM_THREADS=1` (or call `LinearAlgebra.BLAS.set_num_threads(1)`) to avoid thread oversubscription inside HiPO's parallel factorization.

## License

This package retains the MIT license from `HiGHS.jl` (see [LICENSE.md](LICENSE.md)). The underlying `TZ_HiGHS_jll` artifact includes HiPO/METIS under Apache 2.0 alongside HiGHS under MIT.
