#!/bin/bash
set -e
dir="$(cd "$(dirname "$0")" && pwd)"
case "${1:-}" in
 hla_jobs) exec bash "$dir/hla_jobs.sh" ;;
 hla_parse) exec bash "$dir/hla_parse.sh" ;;
 vep_jobs) exec bash "$dir/vep_jobs.sh" ;;
 pvac_jobs) exec bash "$dir/pvac_jobs.sh" ;;
 count) exec Rscript "$dir/count.R" ;;
 merge) exec Rscript "$dir/merge.R" ;;
 *) echo "Choose hla_jobs, hla_parse, vep_jobs, pvac_jobs, count or merge" >&2; exit 2 ;;
esac
