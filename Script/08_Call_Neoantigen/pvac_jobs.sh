#### Step3. Run pVACseq ################################################################################

#!/bin/bash
cat file | while read -r a1 a2
do
echo "#!/bin/bash

module load anaconda/4.12.0
conda activate pvactools
cd /example/workspace/projects/analysis/17.pVACseq
workDir=/example/workspace/projects/analysis/17.pVACseq

mkdir -p \${workDir}/results/Group_F-WGS/${a1}
id=${a1}
hladir=/example/workspace/projects/analysis/17.pVACseq/hlascan_HLA/Group_F-WGS
hlaid=${a1}
hlatype=\$(cat \${hladir}/\${hlaid}.pvac.hla.txt)
pvacseq run \${workDir}/annotedVEP/Group_F-WGS/${a1}/\${id}.sorted.pass.snp.indel.vep.vcf \${id} \\
 \${hlatype} \\
 NetMHCpan NetMHC \\
 \${workDir}/results/Group_F-WGS/${a1} \\
 --iedb-install-directory /example/workspace/NetMHC
 if [ \$? -eq 0 ]; then
        touch  /example/workspace/projects/analysis/17.pVACseq/status/ok.pvac.\${id}.status
      else
        echo \"pvac failed\" \${id}
      fi
"> pvacseq-${a1}.sh
done
