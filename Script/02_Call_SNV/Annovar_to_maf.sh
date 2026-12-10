#!/bin/bash
indir=/example/workspace/projects/analysis/28.SNVmerge/Annovar/ExampleDataset  ## ANNOVAR result dir

vs_list=/example/workspace/projects/analysis/28.SNVmerge/Annovar/ExampleDataset/list ## ANNOVAR result dir filename list

outdir1=/example/workspace/projects/analysis/28.SNVmerge/maf/ExampleDataset.coding.maf.gz ## output name of MAF(coding) file
outdir2=/example/workspace/projects/analysis/28.SNVmerge/maf/ExampleDataset.maf.gz ## output name of MAF(allmutation) file

perl maf.pl $vs_list $indir $outdir2 hg38_multianno.txt.gz
perl maf.coding.pl $vs_list $indir $outdir1 hg38_multianno.txt.gz

