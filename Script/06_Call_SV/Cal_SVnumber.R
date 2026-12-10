setwd("/example/workspace/projects/analysis/20.Merge_SV")
file_path <- "/example/workspace/projects/analysis/20.Merge_SV/Group_F-WGS/results" 
file_list <- list.files(file_path,pattern = "\\.vcf(\\.gz)?$")
res <- data.frame(SampleName = character(), SVnumber = integer(), stringsAsFactors = FALSE)

for (file_name in file_list) {
  file_full_path <- file.path(file_path, file_name)
#  comment_lines <- sum(grepl("^#", lines,perl = TRUE))  
  records <- readLines(file_full_path)
  line_count <- sum(nzchar(records) & !startsWith(records, "#"))

  res <- rbind(res, data.frame(SampleName = file_name, SVnumber = line_count, stringsAsFactors = FALSE))
}
write.table(res, "/example/workspace/projects/analysis/20.Merge_SV/Group_F-WGS-Urine/Group_F-WGS_final_SVnumber.txt",quote = F,sep = "\t",row.names = F)
