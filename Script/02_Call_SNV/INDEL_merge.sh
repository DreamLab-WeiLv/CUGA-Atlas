#!/bin/bash

cat file|while read -r a1 a2
do
# !!! 01. Merge Mutect2 and strelka2 Indel vcf #
cd /example/workspace/projects/28.SNVmerge
sample=${a1}
Mutect2Dir=/example/workspace/projects/analysis/09.gatk/FinalVCF/INDEL/
Mutect2Vcf=${Mutect2Dir}/${sample}.m2.SplitMulti.indel.vcf
strelka2Dir=/example/workspace/projects/analysis/10.strelka2/FinalVCF/SNP/ExampleDataset
strelka2Vcf=${strelka2Dir}/${sample}.indel.vcf.gz

mkdir -p /example/workspace/projects/analysis/28.SNVmerge/MergeIndel/ExampleDataset
bedtools intersect -u -a ${Mutect2Vcf} -b ${strelka2Vcf} > MergeIndel/Group_F-WGS/${sample}_merge.indel.vcf

# 02. Merge Indel and SNP vcf ##
snp=/example/workspace/projects/analysis/09.gatk/FinalVCF/SNP/ExampleDataset/${sample}.m2.SplitMulti.snp.vcf
mergeIndel=/example/workspace/projects/analysis/28.SNVmerge/MergeIndel/Group_F-WGS/${sample}_merge.indel.vcf

cat ${snp} ${mergeIndel} > /example/workspace/projects/analysis/28.SNVmerge/MergeSnpIndel/Group_F-WGS-tmp/${sample}.fin.snp.indel.vcf
# 03. Filter PASS
gatk=/example/software/gatk-4.2.5.0/gatk
ref=/example/workspace/genome/GRCh38.p13/GRCh38.p13.genome.fa
unpassDir=/example/workspace/projects/analysis/28.SNVmerge/MergeSnpIndel/

mkdir -p /example/workspace/projects/analysis/28.SNVmerge/MergeSnpIndel/ExampleDataset/PASS
${gatk} --java-options "-Xmx40G -Djava.io.tmdir=/example/workspace/projects/analysis/09.gatk/tmp" SelectVariants -R ${ref} -V ${unpassDir}/${sample}.fin.snp.indel.vcf --exclude-filtered -O ${unpassDir}/PASS/${sample}.pass.fin.snp.indel.vcf
done


