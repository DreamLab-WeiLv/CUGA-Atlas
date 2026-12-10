#### Step3. Run VEP annotation ################################################################################
#!/bin/bash
cat file | while read -r a1 a2
do
echo "#!/bin/bash

## Use VEP to annotate Mutect2 VCF file ##
module load anaconda/4.12.0
conda activate VEP
## Input somatic mutation vcf file (Mutect2/strelka2/MuSE)
# 01.Using the vcf-genotype-annotator to add genotype information to your VCF (strelka2 required!! Mutect2 no need~)
#conda activate pvactools
#vcf-genotype-annotator vcf sample_name 0/1 -o gt_annotated_vcf  (0/1 same with Mutect2)

# 02. Running VEP
outDir=/example/workspace/projects/analysis/17.pVACseq/annotedVEP/Group_F-WGS/${a1}
mkdir -p \${outDir}
id=${a1}
vep \\
  --input_file /example/workspace/projects/analysis/28.SNVmerge/MergeSnpIndel/Group_F-WGS/PASS/sorted/\${id}.sorted.pass.fin.snp.indel.vcf \\
  --output_file \${outDir}/\${id}.sorted.pass.snp.indel.vep.vcf \\
  --format vcf --vcf --symbol --terms SO --tsl \\
  --hgvs --fasta /example/workspace/genome/hg38full/hg38full.fa \\
  --offline --cache \\
  --plugin Downstream --plugin Wildtype --plugin Frameshift \\
  --dir_plugins /example/workspace/projects/analysis/17.pVACseq/vep/Plugins/ \\
  --pick  

  if [ \$? -eq 0 ]; then
        touch  /example/workspace/projects/analysis/17.pVACseq/status/ok.vep.\${id}.status
      else
        echo \"vep failed\" \${id}
      fi"> vep_${a1}.sh
done
