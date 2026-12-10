#!/bin/bash

sample_prefix="SAMPLE_001"
bind_dir="/path/to/shared_data"
data_dir="${bind_dir}/jabba_data"
container="/path/to/containers/jabba_cplex.sif"
partition="your_partition"
cores=44

purity="${PURITY:?Set PURITY for the input sample}"
ploidy="${PLOIDY:?Set PLOIDY for the input sample}"

sv_vcf="${data_dir}/${sample_prefix}.svaba.somatic.sv.vcf"
coverage="${data_dir}/${sample_prefix}.jabba.coverage.txt"
out_dir="${data_dir}/${sample_prefix}"

srun -p "${partition}" -c "${cores}" --mem 0 singularity exec \
    --bind "${bind_dir}" \
    --env CPLEX_DIR=/opt/cplex \
    --env PATH=/usr/local/bin:/usr/bin:/bin:/opt/cplex/cplex/bin/x86-64_linux \
    --env LD_LIBRARY_PATH=/opt/cplex/cplex/bin/x86-64_linux:/opt/cplex/cplex/lib/x86-64_linux/static_pic \
    "${container}" \
    /usr/local/lib/R/site-library/JaBbA/extdata/jba \
    "${sv_vcf}" \
    "${coverage}" \
    --purity "${purity}" \
    --ploidy "${ploidy}" \
    --cores "${cores}" \
    -o "${out_dir}" \
    -n "${sample_prefix}"
