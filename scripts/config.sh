#!/bin/bash

PRODUTION_HOST=openproduct
PRODUCTION_HOME_DIR=/home/kaja9241/
DUMP_PATH=$PRODUCTION_HOME_DIR/openproduct-db/db/data
PRODUCTION_SCRIPT_DIR=$PRODUCTION_HOME_DIR/scripts

ENV=""
if [ -e .env.local ]; then
        echo "Developpement environment"
	source .env.local
        ENV=dev
else if [ -e $PRODUCTION_HOME_DIR/.env ]; then
        echo "Production environment"
	source $PRODUCTION_HOME_DIR/.env
        ENV=prod
else
        echo "Unknown environment => Exit"
        exit 1
fi fi
PGPASSWORD="$DATABASE_PASSWORD"
export PGPASSWORD

