#### Step2. Process HLAscan results ################################################################################
#!/bin/bash
cat file | while read i a1
do
id=${i}
hla=/example/workspace/projects/analysis/27.HLAscan/HLA_res/Group_F-WGS-batch_a/${id}.hla.txt
grep -A 5 'HLA-A' ${hla} |grep -A 2 'HLA-Types'|awk '{print $3}'|tail -2 >> HLA-tmp
grep -A 5 'HLA-B' ${hla} |grep -A 2 'HLA-Types'|awk '{print $3}'|tail -2 >> HLA-tmp
grep -A 5 'HLA-C' ${hla} |grep -A 2 'HLA-Types'|awk '{print $3}'|tail -2 >> HLA-tmp
cut -d: -f1,2 HLA-tmp > ${i}-HLA-tmp
paste -d '' name ${i}-HLA-tmp > ${i}-HLA-tmp-1
cat ${i}-HLA-tmp-1 | tr '\n' ',' > /example/workspace/projects/analysis/17.pVACseq/hlascan_HLA/Group_F-WGS/${id}.pvac.hla.txt
sed -i '$ s/,$//' /example/workspace/projects/analysis/17.pVACseq/hlascan_HLA/Group_F-WGS/${id}.pvac.hla.txt
rm ${i}-HLA-tmp
rm HLA-tmp
rm ${i}-HLA-tmp-1
done

#!/bin/bash
cat file | while read i a1
do
workdir=/example/workspace/projects/analysis/17.pVACseq/hlascan_HLA/Group_F-WGS
id=${i}
input_file=${workdir}/${i}.pvac.hla.txt
output_file=${workdir}/${id}.pvac.hla.txt

awk 'BEGIN{FS=OFS=","} {for(i=1; i<=NF; i++) {if($i ~ /[0-9]/) printf("%s%s", $i, (i==NF?"":OFS))} printf("\n")}' ${input_file} > tmp_${i}
sed 's/,$//' tmp_${i} > ${output_file}
rm tmp_${i}
done
