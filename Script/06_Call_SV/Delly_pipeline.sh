#!/bin/bash

tumor=DEMO_B_TUMOR
normal=DEMO_B_NORMAL
data_dir=/example/workspace/projects/analysis/ProcessBAM/alignData/Urine_WGS
cd /example/workspace/projects/analysis/Delly
currentdir=`pwd`

source activate SVcaller
source /example/workspace/biosoft/source_me

##echo '====== 1. delly call ========================================
delly call -o ${currentdir}/calls/${tumor}.sv.bcf -g /example/workspace/genome/hg38full/hg38full.fa\
   ${data_dir}/${tumor}.cs.rmdup.sort.bam \
   /example/workspace/projects/SourceStudy/WGS_panbam/${normal}.cs.rmdup.sort.bam

##echo '====== 2. get tsvfile ========================================
echo -e "${tumor}\ttumor\n${normal}\tcontrol" > ${currentdir}/tsv_file/${tumor}.sample.tsv 

##echo '====== 3. delly filter ========================================
delly filter -f somatic -o ${currentdir}/filter/${tumor}.sv.ft.bcf \
   -s ${currentdir}/tsv_file/${tumor}.sample.tsv \
   ${currentdir}/calls/${tumor}.sv.bcf

##echo '====== 4. transfer to vcf ========================================
/example/software/bcftools-1.11/bin/bcftools view ${currentdir}/filter/${tumor}.sv.ft.bcf > ${currentdir}/results/${tumor}.sv.delly.ft.vcf

##echo '====== 5. delly filter pass ========================================
file_list=`ls /example/workspace/projects/analysis/Delly/results`
for i in ${file_list}
do
awk -F "\t" 'BEGIN{OFS="\t"} $7 == "PASS" {print $0}' /example/workspace/projects/analysis/Delly/results/${i} > /example/workspace/projects/analysis/Delly/fin/${i}
done

if [ $? -eq 0 ]; then
      touch /example/workspace/projects/analysis/Delly/status/ok.delly.${tumor}.status
    else
      echo "delly failed" ${tumor}
    fi
