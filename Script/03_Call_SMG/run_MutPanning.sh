#!/bin/bash
conda activate /example/workspace_c/.conda/envs/java

ff="/example/workspace_c/study/MutPanningV2-master/"
cd $ff

sed 's/chr//g' cohort_coding_mutation.maf.hg19 > Study_Mutation_hg19.maf

java -Xmx8G -classpath $ff/commons-math3-3.6.1.jar:$ff/jdistlib-0.4.5-bin.jar:$ff MutPanning "Study_coding_dupfromcase/" "Study_Mutation_hg19.maf" "Study_coding_dupfromcase.txt" "Hg19/"
