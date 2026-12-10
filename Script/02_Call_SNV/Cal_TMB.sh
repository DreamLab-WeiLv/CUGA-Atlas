#!/bin/bash

maf=ExampleDataset.coding.maf.gz  ## maf file
sample=ExampleDataset.coding  ## output prefix
ref=/example/workspace/genome/GRCh38.p13/GRCh38.p13.genome.fa ## reference 

perl ToBed_SBS.pl ../maf/${maf} ${sample}_coding.bed
perl GetContexts.pl $ref ${sample}_coding.bed ${sample}_coding_SBS_contexts.txt
perl Add_APOBEC.pl ${sample}_coding_SBS_contexts.txt ../maf/${maf} ../maf/${sample}.coding.APOBEC.tsv
perl TMB_Stat.pl ../maf/${sample}.coding.APOBEC.tsv ../maf/${sample}.coding.SomaticMutationsPerMb.tsv "$TARGET_BP" "$QC_SAMPLES"
