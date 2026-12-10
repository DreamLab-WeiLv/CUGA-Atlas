#!/bin/bash

export AA_DATA_REPO=/example/workspace/biosoft/data_repo
export AC_SRC=/example/workspace/biosoft/AmpliconClassifier-1.0.0
currentdir=/example/workspace/projects/analysis/08.runAA
input=/example/workspace/projects/analysis/08.runAA/Pick_Up_results/AC_all_Study/all_Study/all_Study_features_to_graph.txt

module load anaconda/4.12.0
conda activate SVcaller

cd /example/workspace/projects/analysis/08.runAA/Pick_Up_results/AC_all_Study/all_Study/
python ${AC_SRC}/feature_similarity.py --ref GRCh38 --feature_input ${input}

