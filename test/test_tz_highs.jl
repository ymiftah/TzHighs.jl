# Copyright (c) 2019 Mathieu Besançon, Oscar Dowson, and contributors
#
# Use of this source code is governed by an MIT-style license that can be found
# in the LICENSE.md file or at https://opensource.org/licenses/MIT.

module TestTzHighs

using Test
import MathOptInterface as MOI
import TzHighs

function runtests()
    is_test(name) = startswith("$name", "test_")
    @testset "$name" for name in filter(is_test, names(@__MODULE__; all = true))
        getfield(@__MODULE__, name)()
    end
end

function test_hipo_scaling_implied_bounds_default()
    ptr = TzHighs.Highs_create()
    val = Ref{Cint}(-1)
    status = TzHighs.Highs_getBoolOptionValue(
        ptr,
        "hipo_scaling_implied_bounds",
        val,
    )
    TzHighs.Highs_destroy(ptr)
    @test status == TzHighs.kHighsStatusOk
    @test val[] == 1
    return
end

function test_hipo_solve_lp()
    model = TzHighs.Optimizer()
    MOI.set(model, MOI.Silent(), true)
    MOI.set(model, MOI.RawOptimizerAttribute("solver"), "hipo")
    x = MOI.add_variables(model, 2)
    MOI.add_constraint.(model, x, MOI.GreaterThan(0.0))
    MOI.add_constraint(model, 1.0 * x[1] + 1.0 * x[2], MOI.GreaterThan(3.0))
    MOI.set(model, MOI.ObjectiveSense(), MOI.MIN_SENSE)
    f = 2.0 * x[1] + 3.0 * x[2]
    MOI.set(model, MOI.ObjectiveFunction{typeof(f)}(), f)
    MOI.optimize!(model)
    @test MOI.get(model, MOI.TerminationStatus()) == MOI.OPTIMAL
    @test isapprox(MOI.get(model, MOI.ObjectiveValue()), 6.0; atol = 1e-6)
    @test isapprox(MOI.get(model, MOI.VariablePrimal(), x), [3.0, 0.0]; atol = 1e-6)
    return
end

end # module TestTzHighs

TestTzHighs.runtests()
