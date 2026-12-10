#!/bin/bash
set -e
script_dir="$(cd "$(dirname "$0")" && pwd)"
#!/bin/bash
## Step1. get PASS vcf ##################################################################################################
ln -s /example/workspace/projects/analysis/28.SNVmerge/MergeSnpIndel/Group_C/PASS/*.vcf /example/workspace/projects/analysis/Signature/input_vcf/Group_C/.
## Step1. get SV vcf ##################################################################################################
export SV_INPUT_DIR="${SV_INPUT_DIR:-$PWD/SV_input}"
Rscript "$script_dir/prepare_sv.R"

## Step2. get input matrix ##################################################################################################
module load anaconda/4.12.0
conda activate /example/workspace/.conda/envs/Sigpro
python3 "$script_dir"/get_SVmatrix_input.py  # for SV signature
python3 "$script_dir"/get_matrix.py # for SNV signature
python3 "$script_dir"/get_CNVmatrix_input.py  # for CNV signature


