#!/bin/bash

tumor=DEMO_C_TUMOR
normal=DEMO_C_NORMAL
data_dir=/example/workspace/projects/SourceStudy/WGS_panbam

source activate Python2

cd /example/workspace/projects/analysis/lumpy/prepare
currentdir=`pwd`

echo '============1. Align the tumor data==============='

echo '===========2. Extract the tumor discordant paired-end alignments.======='
samtools view -b -F 1294 ${data_dir}/addLB/${tumor}.cs.rmdup.sort.bam > ${currentdir}/${tumor}.discordants.unsorted.bam
samtools sort -@ 12 -o ${currentdir}/${tumor}.discordants.bam ${currentdir}/${tumor}.discordants.unsorted.bam

echo '============3. Extract the tumor split-read alignments================='

samtools view -h ${data_dir}/addLB/${tumor}.cs.rmdup.sort.bam \
    | /example/workspace/biosoft/lumpy_scripts/extractSplitReads_BwaMem -i stdin \
    | samtools view -Sb - \
    > ${currentdir}/${tumor}.splitters.unsorted.bam
samtools sort -@ 12 -o ${currentdir}/${tumor}.splitters.bam ${currentdir}/${tumor}.splitters.unsorted.bam

echo '==============4.Align the normal data========================='

echo '==============5. Extract the normal discordant paired-end alignments.================'
samtools view -b -F 1294 ${data_dir}/${normal}.cs.rmdup.sort.bam > ${currentdir}/${normal}.discordants.unsorted.bam
samtools sort -@ 12 -o ${currentdir}/${normal}.discordants.bam ${currentdir}/${normal}.discordants.unsorted.bam

echo '==============6. Extract the normal split-read alignments========================'
samtools view -h ${data_dir}/${normal}.cs.rmdup.sort.bam \
    | /example/workspace/biosoft/lumpy_scripts/extractSplitReads_BwaMem -i stdin \
    | samtools view -Sb - \
    >${currentdir}/${normal}.splitters.unsorted.bam
samtools sort -@ 12 -o ${currentdir}/${normal}.splitters.bam ${currentdir}/${normal}.splitters.unsorted.bam

echo '==============7.run_lumpy============================'

lumpyexpress \
    -B ${data_dir}/addLB/${tumor}.cs.rmdup.sort.bam,${data_dir}/${normal}.cs.rmdup.sort.bam \
    -S ${currentdir}/${tumor}.splitters.bam,${currentdir}/${normal}.splitters.bam \
    -D ${currentdir}/${tumor}.discordants.bam,${currentdir}/${normal}.discordants.bam \
    -o /example/workspace/projects/analysis/lumpy/out_vcf/Batch_A/lumpy_${tumor}.vcf

echo '==============8. Run svtyper ========================'
svtyper \
-B /example/workspace/projects/SourceStudy/WGS_panbam/addLB/${tumor}.cs.rmdup.sort.bam,/example/workspace/projects/SourceStudy/WGS_panbam/${normal}.cs.rmdup.sort.bam \
-l /example/workspace/projects/analysis/lumpy/json/${tumor}.bam.json \
-i /example/workspace/projects/analysis/lumpy/out_vcf/Batch_A/lumpy_${tumor}.vcf > /example/workspace/projects/analysis/lumpy/out_vcf/Batch_A/lumpy_${tumor}.sv.vcf


if [ $? -eq 0 ]; then
      touch /example/workspace/projects/analysis/lumpy/status/ok.svtyper.${tumor}.status
    else
      echo "svtyper failed" ${tumor}
    fi

rm -rf /example/workspace/projects/analysis/lumpy/prepare/${normal}.discordants.unsorted.bam
rm -rf /example/workspace/projects/analysis/lumpy/prepare/${tumor}.discordants.unsorted.bam
rm -rf /example/workspace/projects/analysis/lumpy/prepare/${normal}.splitters.unsorted.bam
rm -rf /example/workspace/projects/analysis/lumpy/prepare/${tumor}.splitters.unsorted.bam






