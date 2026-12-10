#!/bin/bash

tumor=DEMO_B_TUMOR
normal=DEMO_B_NORMAL
sample_prefix=DEMO_B_TUMOR
data_dir=/example/workspace/projects/SourceStudy/WGS_panbam
cd /example/workspace/projects/analysis/Manta
currentdir=`pwd`

##set Python2 !!!
source activate Python2
source /example/workspace/biosoft/source_me

##echo '============1.run Manta ============'
/example/workspace/biosoft/manta-1.6.0.centos6_x86_64/bin/configManta.py \
               --normalBam ${data_dir}/${normal}.cs.rmdup.sort.bam \
               --tumorBam /example/workspace/projects/analysis/ProcessBAM/alignData/Urine_WGS/${tumor}.cs.rmdup.sort.bam \
               --referenceFasta /example/workspace/genome/hg38full/hg38full.fa \
               --runDir ${currentdir}/${sample_prefix} 
${currentdir}/${sample_prefix}/runWorkflow.py -j 10 

##echo '============2.transfer INV =========='
gzip -d -c ${currentdir}/${sample_prefix}/results/variants/somaticSV.vcf.gz > ${currentdir}/${sample_prefix}/results/variants/somaticSV.vcf
/example/workspace/biosoft/manta-1.6.0.centos6_x86_64/libexec/convertInversion.py /example/software/samtools-1.11/bin/samtools /example/workspace/genome/hg38full/hg38full.fa ${currentdir}/${sample_prefix}/results/variants/somaticSV.vcf > ${currentdir}/${sample_prefix}/results/variants/${sample_prefix}.sv.vcf 
 

##echo '===========3.filter pass==============='
awk -F "\t" 'BEGIN{OFS="\t"} $7 == "PASS" {print $0}' ${currentdir}/${sample_prefix}/results/variants/${sample_prefix}.sv.vcf > ${currentdir}/fin/${sample_prefix}.sv.manta.pass.vcf

if [ $? -eq 0 ]; then
      touch /example/workspace/projects/analysis/Manta/status/ok.manta.${tumor}.status
    else
      echo "manta failed" ${tumor}
    fi
