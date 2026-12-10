setwd("/example/workspace/projects/analysis/25.Facets/results/")
wdir="/example/workspace/projects/analysis/25.Facets/results/Group_G/"
list <- read.table("/example/workspace/projects/analysis/25.Facets/results/Group_G/id",header = F)
total_chrlen <- as.numeric(248956422+242193529+198295559+190214555+181538259+170805979+
                             159345973+145138636+138394717+135086622+133797422+133275309+
                             114364328+107043718+101991189+90338345+83257441+80373285+
                             58617616+64444167+46709983+50818468)
res <- data.frame(SampleName = character(), WGD = numeric(), stringsAsFactors = F)
for (i in list[,1]) {
  id = paste(i,sep="")
  df <- read.table(paste(wdir,id,"/",id,".vcf.gz",sep = ""),header = F)
  auto <- sub("^chr", "", df$V1) %in% as.character(1:22)
  info <- strsplit(as.character(df$V8[auto]), ";", fixed=TRUE)
  field <- function(key) vapply(info, function(tags) {
    value <- tags[startsWith(tags, paste0(key, "="))]
    if (length(value) != 1L) return(NA_real_)
    suppressWarnings(as.numeric(sub("^[^=]*=", "", value)))
  }, numeric(1))
  total <- field("TCN_EM")
  minor <- field("LCN_EM")
  bp <- abs(field("SVLEN"))
  stopifnot(all(is.finite(bp)), all(bp > 0))
  known <- is.finite(total) & is.finite(minor) & minor >= 0 & total >= 2 * minor
  callable <- sum(bp[known])
  positive <- sum(bp[known & (total - minor >= 2)])
  res <- rbind(res, data.frame(SampleName=i, WGD=if (callable > 0) positive/total_chrlen else NA_real_,
      callable_bp=callable, coverage=callable/total_chrlen,
      fraction_callable=if (callable > 0) positive/callable else NA_real_))
}
write.table(res, file = "/example/workspace/projects/analysis/25.Facets/results/WGD-Group_G.txt",sep = "\t",quote = F, row.names = F, col.names = T)
