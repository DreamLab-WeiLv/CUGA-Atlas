## 01 get input for ISTAT analysis ====================================================================================================
library(readxl)
library(bedtoolsr)
sv <- readxl::read_xlsx("/example/workspace/files/all-Study-ecDNA/SV/Sv-hotspot.xlsx",sheet = 1)
library(dplyr)
library(tidyr)
sc <- readxl::read_xlsx("/example/workspace/files/all-Study-ecDNA/ecDNA/Focal-region.xlsx",sheet = 1)
colnames(sc)[2] <- "boundaries"
sc <- as.data.frame(sc)
sc_amp <- sc[sc$...3=="AMP",]
bed_data <- sc_amp %>%
  tidyr::extract(boundaries, 
          into = c("chrom", "start", "end"), 
          regex = "(.+):(.+)-(.+)", 
          remove = FALSE) %>%
  mutate(
    start = as.numeric(start) - 1, 
    end = as.numeric(end)
  ) %>%
  select(chrom, start, end, cytoband) 

# get bed files
sv_bed <- sv[,1:3]
sc_bed <- bed_data[,1:3]
class(sv_bed$End_bp) # numeric
class(sc_bed$start)
#devtools::install_github("PhanstielLab/bedtoolsr")
library(bedtoolsr)
overlap <- bt.intersect(sv_bed,sc_bed)
setwd(Sys.getenv("ISTAT_WORKDIR"))
write.table(sv_bed,'SV_region_batch_e.bed',sep = '\t',quote = F,row.names = F,col.names = F)
write.table(sc_bed,'Focal_GISTIC_AMP_region.bed',sep = '\t',quote = F,row.names = F,col.names = F)
write.table(overlap,'SVnew_GISTICAMP_overlap.bed',sep = '\t',quote = F,row.names = F,col.names = F)

