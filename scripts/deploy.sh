#!/bin/bash


DO_DUMP=1
DO_CHECK=1
DO_STATIC=1
for arg in "$@"; do
	case "$arg" in
		--no-dump) DO_DUMP=0 ;;
		--no-check) DO_CHECK=0 ;;
		--no-static) DO_STATIC=0 ;;
		--min) DO_DUMP=0; DO_CHECK=0; DO_STATIC=0 ;;
		*) echo "Unknown option: $arg"; echo "Usage: $0 [--no-dump] [--no-check] [--no-static] [--min]"; exit 1 ;;
	esac
done

cd $(dirname $0)
source config.sh
PRODUCTION_DIR=$PRODUCTION_HOME_DIR/public_node

if [ $ENV == "prod" ]; then
	if [ $DO_CHECK -eq 1 ]; then
		echo "Check producers"
		./checkProducers.jl --apply
	fi
	if [ $DO_STATIC -eq 1 ]; then
		echo "Generate static datas"
		./generate_static.jl
		if [ $? -ne 0 ]; then
			echo "Fail generate static datas"
			exit 1
		fi
	fi
fi

cd $PRODUCTION_HOME_DIR/openproduct-svelte4
bun install
bun run build
# npm ci --omit=dev # --production For node_modules

if [ $ENV == "dev" ]; then
	echo "Send to production"
	# rsync -avpzh build package.json  svelte.config.js tailwind.config.js postcss.config.cjs components.json vite.config.ts tsconfig.json drizzle.config.ts src/lib src/routes $PRODUTION_HOST:$PRODUCTION_DIR/
	# rsync -avpzh scripts .env.production $PRODUTION_HOST:~/
else
	echo "Copy to production"
	cp -r build package.json  svelte.config.js tailwind.config.js postcss.config.cjs components.json vite.config.ts tsconfig.json drizzle.config.ts src/lib src/routes $PRODUCTION_DIR/
fi

if [ $DO_DUMP -eq 1 ]; then
	./scripts/db_dump.sh
fi

