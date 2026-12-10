#!/bin/bash
set -e
script_dir="$(cd "$(dirname "$0")" && pwd)"
#!/bin/bash

## 01 get segment file from CNVKit results
module load anaconda/4.12.0
conda activate SVcaller
cd /example/workspace/projects/analysis/11.CNVkit
currentdir=/example/workspace/projects/analysis/11.CNVkit/Group_F-WGS
savedir=/example/workspace/projects/analysis/15.GISTIC2/segment/Study/CNVkit/
mkdir -p $savedir
cat /example/workspace/projects/analysis/11.CNVkit/Group_F-WGS/list | while read i
do
sample_prefix=${i}
cnvkit.py export seg ${currentdir}/${i}/${i}.cs.rmdup.sort.call.cns -o ${savedir}/${i}.seg
done

## 01.2 get segment file from FACET results  (in R)
Rscript "$script_dir/prepare_facets.R"
## 02 run GISTIC !! ======####################################################
cat group |head -1|while read i
do
echo -e "#!/bin/bash

module load anaconda/4.12.0
conda activate SVcaller
cd /example/workspace/biosoft/GISTIC2

currentdir=/example/workspace/projects/analysis/15.GISTIC2
GISTIC=/example/workspace/biosoft/GISTIC2/gistic2
ref=/example/workspace/biosoft/GISTIC2/refgenefiles/hg38.UCSC.add_miR.160920.refgene.mat

#marker_file=/example/workspace/projects/analysis/CNVkit/seg_file/hg_marker_file.txt
savedir=/example/workspace/projects/analysis/15.GISTIC2/results/${i}
mkdir -p \${savedir}

seg_file=/example/workspace/projects/analysis/15.GISTIC2/segment/Facets/Group_F-WGS/Group_F-WGS.seg

\${GISTIC} -b \${savedir} \\
	  -seg \${seg_file} \\
	  -refgene \${ref} \\
	  -conf 0.9 \\
	  -maxseg 20000 \\
	  -genegistic 1 \\
	  -gcm extreme \\
	  -armpeel 1 \\
	  -rx 1 -savegene 1 -broad 1 -brlen 0.5

if [ \$? -eq 0 ]; then
      touch \${currentdir}/status/ok.gistic_dipLogR.status
    else
      echo \"gistic2 failed\"
    fi ">> sb_gistic_${i}.sh
done





