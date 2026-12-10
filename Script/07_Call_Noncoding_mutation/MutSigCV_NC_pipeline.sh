#!/bin/bash
set -e
script_dir="$(cd "$(dirname "$0")" && pwd)"
Rscript "$script_dir/prepare_nc.R"
## run MutSigCV-NC ###########################################################################################
#!/bin/bash

maf=/example/workspace/projects/analysis/Noncoding-Driver/input/cohort_all_mutation_dupfromcase.mutation
for ele in enhancers gc_pc.3utr gc_pc.5utr lncrna lncrna.prom mirna.mat mirna.pre promcore promoters smallrna.ncrna TFBS  
do
out=/example/workspace/projects/analysis/Noncoding-Driver/MutSigCV-NC/cohort_all_mutation_dupfromcase/${ele}
mkdir -p ${out}
module load anaconda/4.12.0 
conda activate SVcaller

MCRROOT=/example/workspace/biosoft/MatlabMCR/v901
export LD_LIBRARY_PATH=.:${MCRROOT}/runtime/glnxa64
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:${MCRROOT}/bin/glnxa64
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:${MCRROOT}/sys/os/glnxa64
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:${MCRROOT}/sys/opengl/lib/glnxa64
cd /example/workspace/biosoft/getzlab-PCAWG-MutSig2CV_NC-master/

bin/MutSig2CV_NC $maf $out run/params/ReferenceModel_${ele}.params.txt

cd ${out}
python /example/workspace/projects/analysis/Noncoding-Driver/shell/NCmatDump.py results.mat > out.xls
done

