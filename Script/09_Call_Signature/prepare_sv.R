d <- read.table('/example/workspace/files/Study_cohort_SV.vcf',sep = "\t",header = T)
d1 <- d[,c(1,2,3,4,5,6,8,9,12)]
library(tidyr)
library(dplyr)
df <- d1 %>%
  mutate(sample = sub("_\\d+$", "", sample)) 
df$chrom1 <- gsub("chr","",df$chrom1)
df$chrom2 <- gsub("chr","",df$chrom2)
required <- c("sample","chrom1","chrom2","start1","end1","start2","end2")
stopifnot(all(required %in% names(df)), all(complete.cases(df[,required])))
message("Input SV records: ", nrow(df))
dest <- Sys.getenv("SV_INPUT_DIR")
stopifnot(nzchar(dest))
dir.create(dest, recursive=TRUE, showWarnings=FALSE)
if (length(list.files(dest, all.files=TRUE, no..=TRUE))) stop("Use an empty SV_INPUT_DIR")
setwd(dest)
for (i in unique(df$sample)) {
  tmp <- df[df$sample==i,]
  write.table(tmp,paste0(i,".bedpe"),sep = "\t",quote = F,row.names = F)
}
