#!/bin/bash

cat file|while read -r a1 a2
do

workdir=/example/workspace/projects/analysis/20.Merge_SV
SURVIVOR=/example/workspace/biosoft/SURVIVOR/Debug/SURVIVOR
id=${a1}

delly=/example/workspace/projects/analysis/03.Delly/fin/Group_G/${id}.delly.sv.vcf
manta=/example/workspace/projects/analysis/04.Manta/fin/Group_G/${id}.manta.sv.pass.vcf
svaba=/example/workspace/projects/analysis/06.SvABA/out_vcf/Group_G/${id}.svaba.sv.vcf
svabaindel=/example/workspace/projects/analysis/06.SvABA/out_indel/Group_G/${id}.svaba.indel.vcf
lumpy=/example/workspace/projects/analysis/07.lumpy/out_vcf/Group_G/lumpy_${id}.sv.vcf

mkdir -p ${workdir}/Group_G/results

cp ${delly} delly_${id}.sv.ft.vcf
cp ${manta} manta_${id}.sv.vcf
cp ${svaba} svaba_${id}.sv.vcf
cp ${svabaindel} svaba_${id}.indel.vcf
cp ${lumpy} lumpy_${id}.sv.vcf

ls delly_${id}.sv.ft.vcf manta_${id}.sv.vcf svaba_${id}.sv.vcf svaba_${id}.indel.vcf lumpy_${id}.sv.vcf  > ${workdir}/Group_G/${id}.txt

${SURVIVOR} merge ${workdir}/Group_G/${id}.txt 1000 2 1 1 0 30 ${workdir}/Group_G/results/mergeSV_${id}.sv.vcf

rm delly_${id}.sv.ft.vcf
rm manta_${id}.sv.vcf
rm svaba_${id}.sv.vcf
rm svaba_${id}.indel.vcf
rm lumpy_${id}.sv.vcf
done

