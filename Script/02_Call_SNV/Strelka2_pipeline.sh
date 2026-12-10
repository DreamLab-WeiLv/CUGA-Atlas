#!/bin/bash

cd /example/workspace/projects/analysis/strelka2

sample_prefix=DEMO_A
tumor=DEMO_A_TUMOR
normal=DEMO_A_NORMAL
currentdir=/example/workspace/projects/analysis/strelka2
data_dir=/example/workspace/projects/SourceStudy/WGS_panbam
normal_bam=/example/workspace/projects/analysis/ProcessBAM/alignData/Batch_A_WGS/DEMO_A_NORMAL.cs.rmdup.sort.bam
ref=/example/workspace/genome/hg38full/hg38full.fa
STRELKA_INSTALL_PATH=/example/workspace/biosoft/strelka-2.9.10.centos6_x86_64
MANTA_ANALYSIS_PATH=/example/workspace/projects/analysis/strelka2

#configuration
${STRELKA_INSTALL_PATH}/bin/configureStrelkaSomaticWorkflow.py \
    --normalBam ${normal_bam}  \
    --tumorBam ${data_dir}/${tumor}.cs.rmdup.sort.bam \
    --referenceFasta ${ref} \
    --runDir ${currentdir}/${tumor}_TB


# execution on a single local machine with 20 parallel jobs
${currentdir}/${tumor}_TB/runWorkflow.py -m local -j 20


if [ $? -eq 0 ]; then
      touch ${currentdir}/status/ok.strelka2.${tumor}.status
    else
      echo "strelka2 failed" ${tumor}
    fi



