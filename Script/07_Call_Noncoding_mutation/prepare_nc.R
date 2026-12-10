## prepare input for MutsigCV-NC in R ########################################################################
d <- read.table("/example/workspace/projects/analysis/12.MutSig/hg38To19/cohort_all_mutation_dupfromcase.maf.hg19.gz",sep="\t",header=T)
d1 <- d[,c(5,6,11,12,13)]
colnames(d1) <- c("Chromosome","Start_position","Reference_Allele","Tumor_Seq_Allele2","Tumor_Sample_Barcode")
d1$Chromosome <- gsub('chr','',d1$Chromosome)
write.table(d1,"/example/workspace/projects/analysis/Noncoding-Driver/input/cohort_all_mutation_dupfromcase.mutation",sep="\t",quote=F,row.names=F)

