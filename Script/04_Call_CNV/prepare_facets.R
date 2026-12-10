#Facets output transfer to segment for GISTIC !
library(tidyverse)
dir="/example/workspace/projects/analysis/25.Facets/results/Group_F-WGS/"
namelist=read.table("/example/workspace/projects/analysis/25.Facets/results/Group_F-WGS/id1",header=F)
savedir="/example/workspace/projects/analysis/15.GISTIC2/segment/Study/Facets/WGS/"
b <- read.table('/example/workspace/projects/analysis/25.Facets/results/diplogR_Group_F-WGS-final_batch_a.txt',sep = '\t',header = T)
for (i in namelist[,1]) {
df <- read.table(paste(dir,i,"/",i,".vcf.gz",sep=""),header = F)
df <- df %>%
  separate(V8, into = c("SVtype", "SVlen","End","Num_Mark","Nhet","Cnlr_median","Maf_R",
                        "Segcluster","Cnlr_median_cluster","Maf_R_cluster","CF_EM","TCN_EM","LCN_EM","CNV_ANN"), sep = ";")
# segment format:
#(1) Sample      (sample name)
#(2) Chromosome      (chromosome number)
#(3) Start Position      (segment start position, in bases)
#(4) End Position      (segment end position, in bases)
#(5) Num Markers      (number of markers in segment)
#(6) Seg.CN      (log2() -1 of copy number)
id <- paste0(i)
df$Sample = paste(i)
df$Cnlr_median <- as.numeric(str_replace(df$Cnlr_median,"CNLR_MEDIAN=",""))
df$End <- as.numeric(str_replace(df$End,"END=",""))
df$Num_Mark <- as.numeric(str_replace(df$Num_Mark,"NUM_MARK=",""))
df_nw = df[,c(22,1,2,10,11,13)]
colnames(df_nw) = c("Sample","Chromosome","Start","End","Num_Markers","Seg.CN")
df_nw$Seg.CN <- df_nw$Seg.CN - b[grepl(id,b$SampleName),2]
write.table(df_nw,paste(savedir,i,".seg",sep=""),sep="\t",row.names=F,quote=F)
}

