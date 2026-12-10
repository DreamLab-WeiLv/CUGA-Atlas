#!/bin/bash
set -e
script_dir="$(cd "$(dirname "$0")" && pwd)"
Rscript "$script_dir/prepare_fml.R"
############## Step2. Run oncodriveFML ###############################################################################

#!/bin/bash

module load anaconda/4.12.0
conda activate oncodrive

input=/example/workspace/projects/analysis/14.OncodriveFML/input/Cohort_C.hg19.maf

region=/example/workspace/projects/analysis/14.OncodriveFML/example/hg19_region/02_promoters_splice_sites_10bp.regions
conf=/example/workspace/projects/analysis/14.OncodriveFML/example/hg19_region/PanCanAtlas.conf
cd /example/workspace/projects/analysis/14.OncodriveFML

oncodrivefml -i ${input} -e ${region} --type noncoding --sequencing wgs --output Cohort_C_promoter



