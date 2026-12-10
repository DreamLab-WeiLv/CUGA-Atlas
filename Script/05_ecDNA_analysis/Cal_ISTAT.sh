#!/bin/bash
set -e
script_dir="$(cd "$(dirname "$0")" && pwd)"
export ISTAT_WORKDIR="${ISTAT_WORKDIR:-$PWD}"
Rscript "$script_dir/prepare_istat.R"
cd "$ISTAT_WORKDIR"
sort -k1,1V -k2,2n -k3,3n SV_region_batch_e.bed > SV_region_sorted.bed
sort -k1,1V -k2,2n -k3,3n Focal_GISTIC_AMP_region.bed > Focal_GISTIC_AMP_region_sort.bed
sort -k1,1V -k2,2n -k3,3n SVnew_GISTICAMP_overlap.bed > SV_GISTIC_AMP_overlap_sort.bed
bedtools merge -i SV_region_sorted.bed > SV_region_sorted_merge.bed
bedtools merge -i Focal_GISTIC_AMP_region_sort.bed > Focal_GISTIC_AMP_region_sort_merge.bed
bedtools merge -i SV_GISTIC_AMP_overlap_sort.bed > SV_GISTIC_AMP_overlap_sort_merge.bed

## 02 Run ISTAT analysis ====================================================================================================
#!/bin/bash
# hg38_chrom_sizes.txt 
/example/workspace/biosoft/ISTAT-1.0.0/bin/istat SV_region_sorted_merge.bed Focal_GISTIC_AMP_region_sort_merge.bed hg38_chrom_sizes.txt 10000 SVnew_GISTIC_AMP_overlap_10000_pval.txt p

## 03 Plot ISTAT results chrmosome bar  =====================================================================================
#!/bin/bash
module load anaconda/4.12.0
conda activate SVcaller
python /example/workspace/projects/analysis/20.Merge_SV/Plot/istat_overlap_karyogram_plot.py  ## istat_overlap_karyogram_plot.py need change the file name(in line 123/131/139/226)






