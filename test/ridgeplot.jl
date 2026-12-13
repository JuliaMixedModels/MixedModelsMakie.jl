f = ridgeplot(b1)
@test save(joinpath(OUTDIR, "ridge_sleepstudy.png"), f)

f = ridgeplot(br; color=(:blue, 0.3), errorbars_attributes=(; whiskerwidth=15))
@test save(joinpath(OUTDIR, "ridge_rankdeficient.png"), f)

for legend_pos in (true, false, :top, :bottom, :left, :right, :axis)
    local f = ridgeplot(b0, b1; show_legend=legend_pos, labels=["intercept-only", "full"])
    @test save(joinpath(OUTDIR, "ridge_sleepstudy_legend_$(legend_pos).png"), f)
end

@test_throws ArgumentError("Inputs differ in coefficient names") ridgeplot(b1, br)

for ptype in (:σ, :ρ, :θ)
    local f = ridgeplot(b2; ptype)
    @test save(joinpath(OUTDIR, "ridge_kb07_$(ptype).png"), f)
end

for ptype in (:σ, :ρ)
    local f = ridgeplot(b2; ptype, group=:item)
    @test save(joinpath(OUTDIR, "ridge_kb07_$(ptype)_item.png"), f)
end

@test_throws ArgumentError ridgeplot(b2; ptype=:β, group=:subj)

for alias in (:sigma, :rho, :theta)
    local f = ridgeplot(b2; ptype=alias)
    @test save(joinpath(OUTDIR, "ridge_kb07_$(alias)_alias.png"), f)
end

f = ridgeplot(b1; histogram=true)
@test save(joinpath(OUTDIR, "ridge_sleepstudy_hist.png"), f)

for ptype in (:σ, :ρ, :θ)
    local f = ridgeplot(b2; ptype, histogram=true)
    @test save(joinpath(OUTDIR, "ridge_kb07_$(ptype)_hist.png"), f)
end

f = ridgeplot(b2; ptype=:σ, histogram=true, bins=20)
@test save(joinpath(OUTDIR, "ridge_kb07_sigma_hist_bins.png"), f)

# the x label is ridgeplot's, not the one set by coefplot!
f = ridgeplot(b1)
@test startswith(only(contents(f[1, 1])).xlabel[], "Normalized bootstrap density")

# previously failed because the density loop clobbered a local variable
f = ridgeplot(b0, b1; conf_level=missing)
@test save(joinpath(OUTDIR, "ridge_sleepstudy_noci.png"), f)

@testset "dodge" begin
    b1zc = parametricbootstrap(MersenneTwister(42), 500, m1zc; progress,
                               optsum_overrides=(; ftol_rel=1e-6))
    labels = ["intercept-only", "zerocorr", "full"]
    f = ridgeplot(b0, b1zc, b1; labels)
    @test save(joinpath(OUTDIR, "ridge_sleepstudy_dodge.png"), f)
    f = ridgeplot(b0, b1zc, b1; labels, dodge=0)
    @test save(joinpath(OUTDIR, "ridge_sleepstudy_nododge.png"), f)
    f = ridgeplot(b1zc, b1; labels=labels[2:3], ptype=:σ, histogram=true)
    @test save(joinpath(OUTDIR, "ridge_sleepstudy_dodge_σ_hist.png"), f)
    @test_throws ArgumentError ridgeplot(b0, b1; dodge=1)

    # downward dodging for ridgeplot, centered for coefplot
    @test MixedModelsMakie._dodge_offsets(3, 0.2; align=:top) ≈ [0.0, -0.1, -0.2]
    @test MixedModelsMakie._dodge_offsets(3, 0.2) ≈ [0.1, 0.0, -0.1]
    @test MixedModelsMakie._dodge_offsets(1, 0.2; align=:top) == [0.0]
    @test_throws ArgumentError MixedModelsMakie._dodge_offsets(2, 0.2; align=:bottom)
end
