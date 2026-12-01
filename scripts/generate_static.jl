#!/usr/bin/env julia
#=
	Generate all the static data of the web site, in the same Julia process and with ONE database
	connection (Julia start-up and connection are slow, so nothing is restarted):
	 1. generateStaticProducerHTML.jl            static/producers/producer_[ID].html
	 2. generateStaticProducerJSON.jl            static/data/producers_[AREA].json
	 3. generateStaticProducersListByProducts.jl static/data/products/p[ID].json
	 4. generateStaticProducersListByTags.jl     static/data/tags/t1.json

	Stops at the first failure (exit code 1). Can be started from any folder.

	Usage:
		./generate_static.jl
=#
# The generators and connect.jl use paths relative to the scripts/ folder.
cd(@__DIR__)

import DBInterface
include("connect.jl")   # defines OpenProduct, ROOT_PATH ... once for all generators
include("generateStaticProducerHTML.jl")
include("generateStaticProducerJSON.jl")
include("generateStaticProducersListByProducts.jl")
include("generateStaticProducersListByTags.jl")

function generateStatic()
	db = OpenProduct.get_connection(ROOT_PATH)
	try
		for (name, generate) in (
				("generateStaticProducerHTML.jl", GenerateStaticProducerHTML.generate),
				("generateStaticProducerJSON.jl", GenerateStaticProducerJSON.generate),
				("generateStaticProducersListByProducts.jl", GenerateStaticProducersListByProducts.generate),
				("generateStaticProducersListByTags.jl", GenerateStaticProducersListByTags.generate))
			println("==> ", name)
			try
				generate(db)
			catch err
				println("Fail run ./", name, ": ", sprint(showerror, err, catch_backtrace()))
				return false
			end
		end
	finally
		DBInterface.close!(db)
	end
	true
end

if abspath(PROGRAM_FILE) == @__FILE__
	generateStatic() || exit(1)
end
