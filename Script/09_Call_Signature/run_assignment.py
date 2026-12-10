from SigProfilerAssignment import Analyzer as Analyze
#Analyze.denovo_fit(samples="/example/workspace/projects/analysis/Signature/input_vcf/cohort_all/output/SBS/Study_cohort_all.SBS96.all",
#                   output="./operator/SBS96_sig15",
#                   input_type="matrix",
#                   signatures="/example/workspace/projects/analysis/Signature/SigProfilerExtractor/Study_SBS96_output_500/SBS96/All_Solutions/SBS96_15_Signatures/Signatures/SBS96_S15_Signatures.txt",
#                   genome_build="GRCh38")

import SigProfilerAssignment as spa

from SigProfilerAssignment import Analyzer as Analyze
Analyze.decompose_fit(samples="/example/workspace/projects/analysis/Signature/input_vcf/cohort_all/output/SBS/Study_cohort_all.SBS96.all", 
                      output="./operator/SBS96_sig15_cosmic",
                      input_type="matrix",
                      signatures="/example/workspace/projects/analysis/Signature/SigProfilerExtractor/Study_SBS96_output_500/SBS96/All_Solutions/SBS96_15_Signatures/Signatures/SBS96_S15_Signatures.txt",
                      genome_build="GRCh38")
