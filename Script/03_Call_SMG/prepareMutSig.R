set.seed(80)
library(maftools)
#clinical information containing survival information and histology.This is optional
setwd("/example/workspace/projects/analysis/28.SNVmerge/maf")
gatk_Group_E_mut <- read.maf(maf="cohort_coding_batch_c_dupfromcase.maf.tsv.gz",verbose=FALSE)  ## read maf file as input 
vc_nonSyn <- c("Missense_Mutation", 
               "Nonsense_Mutation", 
               "Frame_Shift_Ins", 
               "Frame_Shift_Del", 
               "In_Frame_Ins", 
               "In_Frame_Del", 
               "Splice_Site", 
               "ncRNA_exonic",  
               "unknown",       
               "upstream;downstream",
               "upstream")  

mutsig.corrected = prepareMutSig(maf = gatk_Group_E_mut)
write.table(mutsig.corrected, file = "/example/workspace/projects/analysis/12.MutSig/corrected/cohort_coding_batch_c_dupfromcase_mutsig.corrected.tsv",sep = "\t",col.names = F, row.names=F)
