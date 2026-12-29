#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

url="https://www.datos.gov.co/api/v3/views/jbjy-vk9h/query.json"

env_file="$(dirname "${BASH_SOURCE[0]}")/.env"

error() {
    printf 'Error: %s\n' "$1" >&2
    exit 1
}


[ -f "$env_file" ] || error "no existe el archivo $env_file"
[ -r "$env_file" ] || error "no tienes permiso para leer $env_file"


    # Se podria replezarse la tuberia por un archivo .txt 
    # con todos los headers, separados por saltos de linea. Solo es necesario 
    # Solo es necesario remplazar "@-" por "@NOMBRE_DEL_ARCHIVO".

    # Ya no seria necesaria la tuberia, ni el source del .env, ni la subshell

results=$(
    source "$env_file"
    
    [ -n "${SOCRATA_APP_TOKEN:-}" ] || error "falta SOCRATA_APP_TOKEN en $env_file"


    printf 'X-App-Token: %s\n' "$SOCRATA_APP_TOKEN" |
        curl -fsS "$url" \
            -H @- \
            -H "Accept: application/json" \
            -H "Content-Type: application/json" \
            -d '{"query": "SELECT * LIMIT 5"}'|
            jq . 

)

printf "$results"