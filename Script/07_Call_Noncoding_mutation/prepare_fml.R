############## Step1. Prepare oncodriveFML input files ###############################################################################
library(tidyverse)
library(dplyr)
raw_input <- read.table("/example/workspace/projects/analysis/12.MutSig/hg38To19/Cohort_C.maf.hg19.gz",header = T,sep = "\t")
onco_input <- as.data.frame(matrix(nrow = nrow(raw_input),ncol = 5)) 
colnames(onco_input) <- c("CHROMOSOME", "POSITION", "REF", "ALT", "SAMPLE")
#input raw info
onco_input[,1] <- raw_input[,5]
onco_input[,2] <- raw_input[,6]
onco_input[,3] <- raw_input$Reference_Allele
onco_input[,4] <- raw_input$Tumor_Seq_Allele2
onco_input[,5] <- raw_input$Tumor_Sample_Barcode
#process infomation
onco_input[,1] = str_replace(onco_input[,1],"chr","") #remove chr
#output oncodriveFML-inputfile
write.table(onco_input,"/example/workspace/projects/analysis/14.OncodriveFML/input/Cohort_C.hg19.maf", quote = F, row.names = F, sep = "\t")

