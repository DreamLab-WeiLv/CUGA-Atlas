#### Step4. extra_pipetide_number in R ################################################################################
setwd("/example/workspace/projects/analysis/17.pVACseq/results/Group_F-WGS")
dir='/example/workspace/projects/analysis//17.pVACseq/results/Group_F-WGS/'
list=read.table("/example/workspace/projects/analysis//17.pVACseq/results/Group_F-WGS/list",header = F)
peptide_num <- do.call(rbind, lapply(list[,1], function(i) {
  tryCatch({
    d <- read.delim(file.path(dir,i,"MHC_Class_I",paste0(i,".all_epitopes.aggregated.tsv")))
    stopifnot("IC50.MT" %in% names(d))
    score <- as.numeric(as.character(d$IC50.MT))
    if (any(is.na(score) & !is.na(d$IC50.MT))) stop("Invalid IC50.MT")
    data.frame(SampleNames=i, number=sum(score < 500, na.rm=TRUE), status="ok")
  }, error=function(e) data.frame(SampleNames=i, number=NA_integer_, status=conditionMessage(e)))
}))
write.table(peptide_num, "/example/workspace/projects/analysis/17.pVACseq/results/subset_a_peptide_num.txt",quote = F,sep = "\t",row.names = F)
