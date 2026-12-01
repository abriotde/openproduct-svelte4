#!/usr/bin/env julia
#=
# Script to generate JSON list of producer's id by tag. It allow a quick filter by tag on /map.
#
# Run from the scripts/ folder (paths are relative to it). As a library (see generate_static.jl) :
# include this file, then call GenerateStaticProducersListByTags.generate(db). Nothing runs on include.
=#
# Bootstrap once per process: connect.jl defines OpenProduct, ROOT_PATH ... in Main.
isdefined(Main, :OpenProduct) || include("connect.jl")

module GenerateStaticProducersListByTags
import JSON, DBInterface
import ..OpenProduct

function write_tags(producers_tag::Dict{Int, OpenProduct.Tag})::Int
	nb = 0
	filepath = "../static/data/tags/t1.json"
	file = open(filepath, "w") do file
		write(file, JSON.json(collect(values(producers_tag))))
		nb += 1
		# println(filepath, "writen")
	end
	println("File ",filepath," updated.")
	nb
end

# The connection is opened and closed by the caller.
function generate(db)
	producers_tag = OpenProduct.get_all_available_tags()

	sql = "SELECT id, tag FROM producers where tag>0"
	rows = DBInterface.execute(db, sql)
	for row in rows
		id_producer, tag = row
		for t in OpenProduct.convert_tag_to_list(tag)
			push!(producers_tag[t.id+1].producers, id_producer)
		end
	end
	write_tags(producers_tag)
end

function main(argv=ARGS)
	db = OpenProduct.get_connection(Main.ROOT_PATH)
	try
		generate(db)
	finally
		DBInterface.close!(db)
	end
end

end # module GenerateStaticProducersListByTags

# Run only when started as a script, not when included by generate_static.jl.
if abspath(PROGRAM_FILE) == @__FILE__
	GenerateStaticProducersListByTags.main(ARGS)
end
