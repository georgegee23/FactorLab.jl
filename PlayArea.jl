using Statistics, DataFrames

function column_type_check(col::AbstractVector, col_name::AbstractString)
    T = nonmissingtype(eltype(col))

    T === Union{} || isconcretetype(T) ||
        throw(ArgumentError("$(col_name) has non-concrete type $(eltype(col))"))

    return nothing
end

function valid_column(col::AbstractVector, col_name::AbstractString,
                      assets::AbstractVector, dates::AbstractVector)
    
    for i in eachindex(col, assets, dates)
        row_value = col[i]
        ismissing(row_value) || isfinite(row_value) ||
            throw(ArgumentError("$(col_name) is $(row_value) for asset $(assets[i]), date $(dates[i])"))
    end

    return nothing
end

function validate_columns(df)

    for col_name in names(df)
        col = df[!, col_name]
        column_type_check(col, col_name)
    end

    for col_name in names(df, Union{Missing, AbstractFloat})
        valid_column(df[!, col_name], col_name, df.asset, df.date)
    end

    return nothing
end


struct Panel
    df::DataFrame


    function Panel(df)

        !any(ismissing, df.date) || throw(ArgumentError("Missing value in date column"))
        !any(ismissing, df.asset) || throw(ArgumentError("Missing value in asset column"))

        allunique(zip(df.date, df.asset)) || throw(ArgumentError("duplicate keys"))
        validate_columns(df)

        return new(copy(df))
    end
end

good = DataFrame(date = [1, 2], 
    asset = ["A", "A"], 
    ret = [0.01, 0.02]
    )

dupkeys = DataFrame(date = [1, 1], 
    asset = ["A", "A"], 
    ret = [0.01, 0.02]
    )

any_error = DataFrame(date = [1, 2, 3], 
    asset = ["A", "A", "A"], 
    ret = Any[0.01, NaN, 0.02]
    )

asset_missing = DataFrame(date = [1, 2, 3], 
    asset = [missing, "B", "C"], 
    ret = [0.01, -0.01, 0.02]
    )

date_missing = DataFrame(date = [1, missing, 3], 
    asset = ["A", "B", "C"], 
    ret = [0.01, -0.01, 0.02]
    )

#Panel(date_missing)

using Test

@testset "Panel" begin
    @test Panel(good) isa Panel
    @test_throws "ArgumentError: duplicate keys" Panel(dupkeys)
    @test_throws "ArgumentError: ret column has non-concrete type Any" Panel(any_error)
    @test_throws "ArgumentError: Missing value in asset column" Panel(asset_missing)
    @test_throws "ArgumentError: Missing value in date column" Panel(date_missing)

end

[0.01, missing, 0.03] == [0.01, missing, 0.99]

# expected = [0.01, missing, 0.03]
# out = [0.01, missing, 0.03]
# out2 = [missing, 0.01, 0.03]

# @test out .== expected
# @test collect(skipmissing(expected)) == collect(skipmissing(out))
# @test collect(skipmissing(expected)) == collect(skipmissing(out2))

# @test isequal(out,expected)