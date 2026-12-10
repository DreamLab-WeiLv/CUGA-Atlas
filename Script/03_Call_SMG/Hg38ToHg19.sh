#!/bin/bash
set -euo pipefail
outdir=/example/workspace/projects/analysis/12.MutSig/hg38To19
liftOver=/example/software/liftOver/liftOver
hg38Tohg19=/example/software/liftOver/hg38ToHg19.over.chain.gz
maf=/example/workspace/projects/Group_D/maf/Cohort_B.coding.maf.gz ## maf file

sample_prefix=Cohort_B.coding  

script_dir="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$outdir"

perl "$script_dir/ToBed.pl" ${maf} $outdir/${sample_prefix}.maf.hg38.bed 
$liftOver $outdir/${sample_prefix}.maf.hg38.bed $hg38Tohg19 $outdir/${sample_prefix}.maf.hg38Tohg19.bed $outdir/${sample_prefix}.maf.hg38Tohg19_unlifted.bed

perl "$script_dir/NCBI_Build_change_hg19.pl" $outdir/${sample_prefix}.maf.hg38Tohg19.bed ${maf} $outdir/${sample_prefix}.maf.hg19.gz "$HG19_FASTA"

