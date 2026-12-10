#### Step1. Run HLAscan ################################################################################
#!/bin/bash
cat file | while read i a2
do
echo "#!/bin/bash
bam=/example/workspace/projects/analysis/01.ProcessBAM/alignData/Group_F-WGS/${i}.cs.rmdup.sort.bam
for gene in \`cut -f1 /example/workspace/projects/analysis/27.HLAscan/HLAtype\`
do
#bam
outdir=/example/workspace/projects/analysis/27.HLAscan/HLA_res/Group_F-WGS-batch_a
mkdir -p \${outdir}
/example/workspace/biosoft/HLAscan/hla_scan_r_v2.1.4 -b \${bam} -v 38 -d /example/workspace/biosoft/HLAscan/db/HLA-ALL.IMGT -g \${gene} >> \${outdir}/${i}.hla.txt 
done "> ${i}.sh
done
