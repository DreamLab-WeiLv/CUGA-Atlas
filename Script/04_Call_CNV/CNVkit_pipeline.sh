#!/bin/bash

module load anaconda/4.12.0
conda activate SVcaller

cd /example/workspace/projects/analysis/11.CNVkit
currentdir=`pwd`

sample_prefix=DEMO_D
tumor_bam=/example/workspace/projects/analysis/01.ProcessBAM/alignData/Group_E_WGS/DEMO_D_TUMOR.cs.rmdup.sort.bam
normal_bam=/example/workspace/projects/analysis/01.ProcessBAM/alignData/Group_E_WGS/DEMO_D_NORMAL.cs.rmdup.sort.bam
ref=/example/workspace/genome/hg38full/hg38full.fa
annotate_file=/example/workspace/genome/hg38full/refFlat.txt

cnvkit.py batch ${tumor_bam} -n ${normal_bam} -m wgs -f ${ref} -p 20 --annotate ${annotate_file} -d ${currentdir}/${sample_prefix}

if [ $? -eq 0 ]; then
      touch ${currentdir}/status/ok.cnvkit.${sample_prefix}.status
    else
      echo "cnvkit failed" ${sample_prefix}
    fi






