#!/bin/bash
cat file | while read -r a1 a2
do
echo "#!/bin/bash
module load anaconda/4.12.0
conda activate facet

tumor=${a1}
normal=${a2}
workdir=/example/workspace/projects/analysis/25.Facets
tumorbam=/example/workspace/projects/analysis/01.ProcessBAM/alignData/Group_G/\${tumor}.cs.rmdup.sort.bam
normalbam=/example/workspace/projects/analysis/01.ProcessBAM/alignData/Group_G/\${normal}.cs.rmdup.sort.bam
dbSNP=\${workdir}/ref/dbsnp_151.common.hg38.vcf.gz
mkdir -p \${workdir}/results/Group_G/\${tumor}

cnv_facets.R -t \${tumorbam} -n \${normalbam} -vcf \${dbSNP} -o \${workdir}/results/Group_G/\${tumor}/\${tumor}


if [ \$? -eq 0 ]; then
      touch  \${workdir}/status/ok.facets.\${tumor}.status
    else
      echo \"facets failed\" \${tumor}
    fi" >> facet_${a1}.sh
done

