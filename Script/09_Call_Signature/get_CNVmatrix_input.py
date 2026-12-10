from SigProfilerMatrixGenerator.scripts import CNVMatrixGenerator as scna
file_type = "FACETS"
input_file = "/example/workspace/projects/analysis/25.Facets/results/seg_tsv/Study_cohort_all_facet_seg_forSiginput.tsv"
output_path = "/example/workspace/projects/analysis/Signature/input_vcf/CNV_FACET_cohort/"
project = "FACETS_test"
scna.generateCNVMatrix(file_type, input_file, project, output_path)


