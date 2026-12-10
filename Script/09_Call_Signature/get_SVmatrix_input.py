from SigProfilerMatrixGenerator.scripts import SVMatrixGenerator as sv
#input_dir = "/example/workspace/projects/analysis/Signature/shell/input_SV/"
#input_dir = "/example/workspace/projects/analysis/Signature/shell/SV_input_sigprofiler/"
#input_dir = "/example/workspace/projects/analysis/Signature/shell/SV_input_sigprofiler_manta_cohort"
#input_dir="/example/workspace/projects/analysis/Signature/shell/SV_input_sigprofiler_lumpy_cohort"

import os
input_dir = os.environ["SV_INPUT_DIR"]
output_dir = "/example/workspace/projects/analysis/Signature/input_vcf/Study_SV_svaba"
project = "Study_SV_cohort_svaba"
sv.generateSVMatrix(input_dir, project, output_dir)

