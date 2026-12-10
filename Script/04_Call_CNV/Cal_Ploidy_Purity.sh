#!/bin/bash
## Get Purity and Ploidy
output=/example/workspace/projects/analysis/25.Facets/results/dipLogR_Group_F-WES_subset.txt
echo -e "SampleName\tdipLogR" > $output
cat /example/workspace/projects/analysis/25.Facets/results/Group_F-WES/id2|while read -r i a
do
workdir=/example/workspace/projects/analysis/25.Facets/results/Group_F-WES
vcf=${workdir}/${i}/${i}.vcf.gz
dip=$(less -S $vcf | grep "^##dipLogR" | cut -d "=" -f 2)

# Print values to text file
echo -e "${i}\t${dip}">> $output
done 

output=/example/workspace/projects/analysis/25.Facets/results/Ploidy_Group_F-WGS-final_batch_a.txt
echo -e "SampleName\tPurity\tPloidy" > $output
cat /example/workspace/projects/analysis/25.Facets/results/Group_F-WES/id2|while read -r i a
do
workdir=/example/workspace/projects/analysis/25.Facets/results/Group_F-WES
vcf=${workdir}/${i}/${i}.vcf.gz

purity=$(less -S $vcf | grep "^##purity" | cut -d "=" -f 2)
ploidy=$(less -S $vcf | grep "^##ploidy" | cut -d "=" -f 2)

# Print values to text file
echo -e "${i}\t${purity}\t${ploidy}">> $output
done 
