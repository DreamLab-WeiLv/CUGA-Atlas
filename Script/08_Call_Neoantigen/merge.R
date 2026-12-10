#### Step5. merge all pipetide results in R ################################################################################
setwd('/example/workspace_b/17.pVACseq/results/')
dir="/example/workspace/projects/analysis/17.pVACseq/results/Group_C/"
merged_df <- data.frame()
names = read.table('/example/workspace/projects/analysis/17.pVACseq/shell/subset',header = F)
for (i in names[,1]) {
  dn = read.table(paste0(dir,i,"/MHC_Class_I/",i,'T.all_epitopes.aggregated.tsv'),sep = '\t',header = T) 
  dn = dn[,c('ID','Gene','Best.Peptide','IC50.MT')]
  dn$sample = i
  merged_df = rbind(merged_df,dn)
}
write.table(merged_df,'/example/workspace/projects/analysis/17.pVACseq/results/subset_b_peptide.tsv',sep = '\t',row.names = F,quote = F)


