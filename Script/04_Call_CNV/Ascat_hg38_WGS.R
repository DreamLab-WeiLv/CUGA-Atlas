#!/usr/bin/env Rscript

# Use absolute input paths and aliases such as SAMPLE_001_T and SAMPLE_001_N.
args <- commandArgs(trailingOnly = TRUE)

if (length(args) != 10) {
  stop(paste(
    "Usage: Rscript ASCAT_hg38_WGS.R",
    "<tumor_bam> <normal_bam> <tumor_name> <normal_name> <output_dir>",
    "<ascat_ref_dir> <gc_file> <rt_file> <XX|XY> <threads>"
  ))
}

tumour_bam  <- args[1]
normal_bam  <- args[2]
name_tumour <- args[3]
name_normal <- args[4]
out_dir     <- args[5]
ref_dir     <- args[6]
gc_file     <- args[7]
rt_file     <- args[8]
gender      <- toupper(args[9])
nthreads    <- as.integer(args[10])

if (!(gender %in% c("XX", "XY"))) {
  stop("ASCAT gender must be XX or XY")
}
if (is.na(nthreads) || nthreads < 1) {
  stop("ASCAT threads must be a positive integer")
}

required_files <- c(
  tumour_bam,
  normal_bam,
  paste0(tumour_bam, ".bai"),
  paste0(normal_bam, ".bai"),
  file.path(ref_dir, "G1000_alleles_hg38_chr1.txt"),
  file.path(ref_dir, "G1000_loci_hg38_chr1.txt"),
  gc_file,
  rt_file
)
for (resource in required_files) {
  if (!file.exists(resource) || file.info(resource)$size == 0) {
    stop(paste("Missing or empty ASCAT input/resource:", resource))
  }
}

dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
setwd(out_dir)

suppressPackageStartupMessages(library(ASCAT))

cat("== ASCAT WGS HTS START ==\n")

ascat.prepareHTS(
  tumourseqfile = tumour_bam,
  normalseqfile = normal_bam,
  tumourname = name_tumour,
  normalname = name_normal,
  allelecounter_exe = "alleleCounter",
  alleles.prefix = file.path(ref_dir, "G1000_alleles_hg38_chr"),
  loci.prefix = file.path(ref_dir, "G1000_loci_hg38_chr"),
  gender = gender,
  genomeVersion = "hg38",
  nthreads = nthreads,
  tumourLogR_file = "Tumor_LogR.txt",
  tumourBAF_file = "Tumor_BAF.txt",
  normalLogR_file = "Germline_LogR.txt",
  normalBAF_file = "Germline_BAF.txt"
)

ascat.bc <- ascat.loadData(
  Tumor_LogR_file = "Tumor_LogR.txt",
  Tumor_BAF_file = "Tumor_BAF.txt",
  Germline_LogR_file = "Germline_LogR.txt",
  Germline_BAF_file = "Germline_BAF.txt",
  gender = gender,
  genomeVersion = "hg38",
  isTargetedSeq = FALSE
)

ascat.bc <- ascat.correctLogR(
  ascat.bc,
  GCcontentfile = gc_file,
  replictimingfile = rt_file
)

ascat.bc <- ascat.aspcf(ascat.bc, penalty = 25)
ascat.output <- ascat.runAscat(ascat.bc, gamma = 1, write_segments = TRUE)

purity <- ascat.output$purity
ploidy <- ascat.output$ploidy
if (
  is.null(purity) || is.null(ploidy) ||
  length(purity) == 0 || length(ploidy) == 0 ||
  all(is.na(purity)) || all(is.na(ploidy))
) {
  stop(paste("ASCAT did not produce valid purity/ploidy for", name_tumour))
}

segments_file <- paste0(name_tumour, ".segments.txt")
if (!file.exists(segments_file) || file.info(segments_file)$size == 0) {
  stop(paste("ASCAT did not produce a non-empty segments file:", segments_file))
}

write.table(
  data.frame(Sample = name_tumour, Purity = purity, Ploidy = ploidy),
  file = "ascat_summary.txt",
  sep = "\t",
  quote = FALSE,
  row.names = FALSE
)

png("ascat_profile.png", width = 1200, height = 800)
ascat.plotSegmentedData(ascat.bc)
dev.off()

cat("== ASCAT WGS FINISHED ==\n")
