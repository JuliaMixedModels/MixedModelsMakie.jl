f = coefplot(m1)
@test save(joinpath(OUTDIR, "coef_sleepstudy.png"), f)

for legend_pos in (true, false, :top, :bottom, :left, :right, :axis)
    local f = coefplot(m0, m1zc, m1; show_legend=legend_pos,
                       labels=["intercept", "zerocorr", "full"])
    @test save(joinpath(OUTDIR, "coef_sleepstudy_legend_$(legend_pos).png"), f)
end

@test_throws ArgumentError("Inputs differ in coefficient names") coefplot(m1, mr)

f = coefplot(b1)
@test save(joinpath(OUTDIR, "coef_sleepstudy_boot.png"), f)

f = coefplot(mr)
@test save(joinpath(OUTDIR, "coef_rankdeficient.png"), f)

f = coefplot(br)
@test save(joinpath(OUTDIR, "coef_rankdeficient_boot.png"), f)

for ptype in (:σ, :ρ, :θ)
    local f = coefplot(b1; ptype)
    @test save(joinpath(OUTDIR, "coef_sleepstudy_boot_$(ptype).png"), f)
end

for ptype in (:σ, :ρ)
    local f = coefplot(b2; ptype, group=:item)
    @test save(joinpath(OUTDIR, "coef_kb07_$(ptype)_item.png"), f)
end

@testset "MixedModelProfile" begin
    prc = profile(m1)
    f = coefplot(prc)
    @test save(joinpath(OUTDIR, "coef_sleepstudy_profile.png"), f)
    for ptype in (:σ, :θ)
        local f = coefplot(prc; ptype)
        @test save(joinpath(OUTDIR, "coef_sleepstudy_profile_$(ptype).png"), f)
    end
    f = coefplot(m1, prc, b1; labels=["Wald", "profile", "bootstrap"])
    @test save(joinpath(OUTDIR, "coef_sleepstudy_profile_vs_boot.png"), f)
    f = coefplot(prc, b1; ptype=:σ, labels=["profile", "bootstrap"])
    @test save(joinpath(OUTDIR, "coef_sleepstudy_profile_vs_boot_σ.png"), f)

    ci = MixedModelsMakie.confint_table(prc)
    ref = DataFrame(Tables.rowtable(confint(prc)))
    filter!(:par => startswith("β") ∘ string, ref)
    @test ci.coefname == fixefnames(m1)
    @test ci.estimate ≈ ref.estimate
    @test ci.lower ≈ ref.lower
    @test ci.upper ≈ ref.upper

    ci = MixedModelsMakie.confint_table(prc; ptype=:σ)
    @test ci.coefname == MixedModelsMakie.confint_table(b1; ptype=:σ).coefname
    @test last(ci.estimate) ≈ m1.σ
    @test MixedModelsMakie.confint_table(prc; ptype=:σ, group=:subj).coefname ==
          ["subj: (Intercept)", "subj: days"]
    @test MixedModelsMakie.confint_table(prc; ptype=:θ).coefname == ["θ1", "θ2", "θ3"]
    @test MixedModelsMakie.confint_table(prc; show_intercept=false).coefname == ["days"]
    @test all(ci.lower .< ci.estimate .< ci.upper)

    @test_throws ArgumentError coefplot(prc; ptype=:ρ)
    @test_throws ArgumentError coefplot(prc; group=:subj)
    @test_throws ArgumentError coefplot(prc; ptype=:σ, group=:item)
end

@testset "dodge" begin
    f = coefplot(m0, m1zc, m1; dodge=0, labels=["intercept", "zerocorr", "full"])
    @test save(joinpath(OUTDIR, "coef_sleepstudy_nododge.png"), f)
    f = coefplot(m0, m1zc, m1; dodge=0.6, labels=["intercept", "zerocorr", "full"])
    @test save(joinpath(OUTDIR, "coef_sleepstudy_dodge_0.6.png"), f)
    # no effect for a single model
    @test save(joinpath(OUTDIR, "coef_sleepstudy_dodge_single.png"),
               coefplot(m1; dodge=0.6))
    @test_throws ArgumentError coefplot(m0, m1; dodge=1)
    @test_throws ArgumentError coefplot(m0, m1; dodge=-0.1)
end
