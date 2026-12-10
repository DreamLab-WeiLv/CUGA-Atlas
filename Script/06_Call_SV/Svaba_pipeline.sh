#!/bin/bash

sample_prefix=DEMO_B_TUMOR
ref=/example/workspace/genome/hg38full/hg38full.fa
data_dir=/example/workspace/projects/analysis/ProcessBAM/alignData/Urine_WGS
tumor=DEMO_B_TUMOR
normal=DEMO_B_NORMAL
source activate SVcaller
mkdir -p /example/workspace/projects/analysis/SvABA/${sample_prefix}
cd /example/workspace/projects/analysis/SvABA/${sample_prefix}

svaba run -t ${data_dir}/${tumor}.cs.rmdup.sort.bam -n /example/workspace/projects/SourceStudy/WGS_panbam/${normal}.cs.rmdup.sort.bam -a ${sample_prefix} -p 20 -D /example/workspace/genome/dbsnp_indel.vcf -a somatic_run -G ${ref}

if [ $? -eq 0 ]; then
  touch /example/workspace/projects/analysis/SvABA/status/ok.svaba.${sample_prefix}.status
else
  echo "svaba failed" ${sample_prefix}
fi

