library(Seurat)
library(ggplot2)
library(UCell)
library(patchwork)
library(tidyr)
library(dplyr)
library(RColorBrewer)
library(GeneNMF)

setwd('./geneNMF')

# 1. load
seu <- readRDS('Epithelial_Tumor.rds')
DefaultAssay(seu) <- "RNA"

# 2. preprocessing
seu.list <- SplitObject(seu, split.by = "sampleN")
seu.list <- lapply(seu.list, function(x) {
  x <- NormalizeData(x, verbose = FALSE)
  return(x)
})

# 3. run NMF
geneNMF.programs <- multiNMF(
  seu.list, 
  assay = "RNA", 
  k = 4:9,           
  min.exp = 0.05,    
  Ngenes = 2000      
)

# 4. Meta-Programs
geneNMF.metaprograms <- getMetaPrograms(
  geneNMF.programs,
  metric = "cosine",
  weight.explained = 0.8, 
  nMP = 9               
)


# programs Heatmap ################

# ============================================================
# 1. Downsampling function
# ============================================================
downsampleMin <- function(
    cl_members,
    size = 1000,
    seed = 123
) {
  
  ids <- names(cl_members)
  
  if (is.null(ids)) {
    stop("cl_members must have names.")
  }
  
  if (length(ids) <= size) {
    return(ids)
  }
  
  patient <- sub(
    "\\.k[0-9]+.*$",
    "",
    ids
  )
  
  mp <- as.character(cl_members)
  mp[is.na(mp)] <- "Unknown"
  
  strata <- interaction(
    patient,
    mp,
    drop = TRUE
  )
  
  groups <- split(ids, strata)
  
  # If too many Patient x MP groups,
  # stratify by Patient instead
  if (length(groups) > size) {
    
    groups <- split(ids, patient)
    
    if (length(groups) > size) {
      stop("Downsampling size is smaller than the number of Patients.")
    }
  }
  
  set.seed(seed)
  
  # Keep one program from each group
  selected <- vapply(
    groups,
    function(x) sample(x, 1),
    character(1)
  )
  
  # Randomly select remaining programs
  remaining <- setdiff(ids, selected)
  
  n_extra <- size - length(selected)
  
  if (n_extra > 0) {
    selected <- c(
      selected,
      sample(remaining, n_extra)
    )
  }
  
  return(selected)
}


# ============================================================
# 2. Patient-specific MetaProgram heatmap
# ============================================================

plotMetaPrograms_patient <- function(
    
  mp.res,
  
  similarity.cutoff = c(0, 1),
  
  scale = "none",
  
  downsample = 1000,
  
  seed = 123,
  
  palette = viridis::viridis(
    100,
    option = "A",
    direction = -1
  ),
  
  main = "Clustered Heatmap",
  
  show_rownames = FALSE,
  
  show_colnames = FALSE,
  
  ...
  
) {
  
  # ----------------------------------------------------------
  # 1. Get data
  # ----------------------------------------------------------
  
  J <- mp.res[["programs.similarity"]]
  
  tree <- mp.res[["programs.tree"]]
  
  cl_members <- mp.res[["programs.clusters"]]
  
  labs.order <- labels(as.dendrogram(tree))
  
  
  # ----------------------------------------------------------
  # 2. Downsampling
  # ----------------------------------------------------------
  
  if (length(cl_members) > downsample) {
    
    sid.keep <- downsampleMin(
      cl_members,
      size = downsample,
      seed = seed
    )
    
    labs.order <- labs.order[
      labs.order %in% sid.keep
    ]
  }
  
  cl_members <- cl_members[labs.order]
  
  J <- J[
    labs.order,
    labs.order,
    drop = FALSE
  ]
  
  
  # ----------------------------------------------------------
  # 3. MP annotation
  # ----------------------------------------------------------
  
  cl_names <- names(cl_members)
  cl_members <- as.character(cl_members)
  cl_members[!is.na(cl_members)] <- paste0(
    "MP",
    cl_members[!is.na(cl_members)]
  )
  
  cl_members[is.na(cl_members)] <- "Unknown"
  names(cl_members) <- cl_names
  cluster.order <- unique(cl_members)
  nMP <- length(cluster.order)
  
  # ----------------------------------------------------------
  # 4. Gaps between MPs
  # ----------------------------------------------------------
  
  if (length(cl_members) > 1) {
    
    gaps <- which(
      head(cl_members, -1) !=
        tail(cl_members, -1)
    )
    
  } else {
    
    gaps <- NULL
  }
  
  
  # ----------------------------------------------------------
  # 5. Patient annotation
  # ----------------------------------------------------------
  
  patient <- sub(
    "\\.k[0-9]+.*$",
    "",
    names(cl_members)
  )
  
  patient_levels <- sort(unique(patient))
  
  annotation_col <- data.frame(
    
    Patient = factor(
      patient,
      levels = patient_levels
    ),
    
    Metaprogram = factor(
      cl_members,
      levels = cluster.order
    ),
    
    row.names = names(cl_members)
    
  )
  
  
  # ----------------------------------------------------------
  # 6. Fixed color Patient palette
  # ----------------------------------------------------------
  
  patient_palette <- c(
    
    "#0072B2", "#E69F00", "#009E73", "#D55E00",
    "#CC79A7", "#56B4E9", "#F0E442", "#332288",
    "#88CCEE", "#44AA99", "#117733", "#999933",
    "#DDCC77", "#CC6677", "#882255", "#AA4499",
    "#661100", "#6699CC", "#4477AA", "#228833",
    "#66CCEE", "#AA3377", "#BBBBBB", "#EE7733",
    "#0077BB", "#33BBEE", "#EE3377", "#CC3311",
    "#009988", "#BBBB55", "#7744AA", "#DD7788",
    "#44AA66", "#AA8844", "#557799", "#BB5599",
    "#668822", "#EEAA66", "#3388AA", "#E6550D",
    "#669966", "#995544"
    
  )
  
  n_patients <- length(patient_levels)
  
  if (n_patients > length(patient_palette)) {
    
    stop(
      "More than 42 Patients detected. ",
      "Please extend patient_palette."
    )
    
  }
  
  patient_colors <- setNames(
    patient_palette[seq_len(n_patients)],
    patient_levels
  )
  
  
  # ----------------------------------------------------------
  # 7. Fixed 9-color Metaprogram palette
  # ----------------------------------------------------------
  
  mp_palette <- c(
    
    "MP1"  = "#1B9E77",
    "MP2"  = "#D95F02",
    "MP3"  = "#7570B3",
    "MP4"  = "#E7298A",
    "MP5"  = "#66A61E",
    "MP6"  = "#E6AB02",
    "MP7"  = "#A6761D",
    "MP8"  = "#666666",
    "MP9"  = "#1F78B4"
    
  )
  
  if (!all(cluster.order %in% names(mp_palette))) {
    
    stop(
      "Unexpected Metaprogram detected: ",
      paste(
        setdiff(cluster.order, names(mp_palette)),
        collapse = ", "
      )
    )
  
  }
  
  mp_colors <- mp_palette[cluster.order]
  
  
  # ----------------------------------------------------------
  # 8. Annotation colors
  # ----------------------------------------------------------
  
  annotation_colors_use <- list(
    Patient = patient_colors,
    Metaprogram = mp_colors
  )
  
  
  # ----------------------------------------------------------
  # 9. Similarity cutoff
  # ----------------------------------------------------------
  
  if (length(similarity.cutoff) != 2 ||
      similarity.cutoff[1] > similarity.cutoff[2]) {
    stop("Invalid similarity.cutoff.")
  }
  
  J[J < similarity.cutoff[1]] <-
    similarity.cutoff[1]
  
  J[J > similarity.cutoff[2]] <-
    similarity.cutoff[2]
  
  # ----------------------------------------------------------
  # 10. Plot heatmap
  # ----------------------------------------------------------
  
  ph <- pheatmap::pheatmap(
    
    J,
    
    scale = scale,
    
    color = palette,
    
    main = main,
    
    cluster_rows = FALSE,
    
    cluster_cols = FALSE,
    
    gaps_col = gaps,
    
    gaps_row = gaps,
    
    annotation_col = annotation_col,
    
    annotation_row = NULL,
    
    annotation_colors = annotation_colors_use,
    
    annotation_names_col = TRUE,
    
    annotation_names_row = FALSE,
    
    show_rownames = show_rownames,
    
    show_colnames = show_colnames,
    
    border_color = NA,
    
    ...
    
  )
  
  
  # ----------------------------------------------------------
  # 11. Return results
  # ----------------------------------------------------------
  
  return(list(
    plot = ph,
    patient_colors = patient_colors,
    mp_colors = mp_colors,
    selected_programs = labs.order
  ))
}

result <- plotMetaPrograms_patient(
  geneNMF.metaprograms,
  similarity.cutoff = c(0.1, 1),
  downsample = 1000,
  seed = 123
)

result$plot

pdf(
  "MetaPrograms_heatmap_patient.pdf",
  width = 8,
  height = 7,
  useDingbats = FALSE
)

grid::grid.draw(result$plot$gtable)

dev.off()


# Enrichment ####################

library(msigdbr)
library(fgsea)

top_p <- lapply(geneNMF.metaprograms$metaprograms.genes, function(program) {
  runGSEA(program, universe=rownames(seu), category = "C5", subcategory = "GO:BP")
})
top_p_h <- lapply(geneNMF.metaprograms$metaprograms.genes, function(program) {
  runGSEA(program, universe=rownames(seu), category = "H")
})
top_p_kegg_medicus <- lapply(geneNMF.metaprograms$metaprograms.genes, function(program) {
  runGSEA(program,universe = rownames(seu),category = "C2",subcategory = "CP:KEGG_MEDICUS")
})
top_p_kegg_legacy <- lapply(geneNMF.metaprograms$metaprograms.genes, function(program) {
  runGSEA(program,universe = rownames(seu),category = "C2",subcategory = "CP:KEGG_LEGACY")
})


top_p_fixed <- lapply(top_p, function(df) {
  df$overlapGenes <- sapply(df$overlapGenes, function(x) paste(x, collapse = ","))
  return(as.data.frame(df)) 
})
writexl::write_xlsx(top_p_fixed, path = "top_p_gobp.xlsx")

top_p_fixed <- lapply(top_p_h, function(df) {
  df$overlapGenes <- sapply(df$overlapGenes, function(x) paste(x, collapse = ","))
  return(as.data.frame(df)) 
})
writexl::write_xlsx(top_p_fixed, path = "top_p_h.xlsx")

top_p_fixed <- lapply(top_p_kegg_medicus, function(df) {
  df$overlapGenes <- sapply(df$overlapGenes, function(x) paste(x, collapse = ","))
  return(as.data.frame(df)) 
})
writexl::write_xlsx(top_p_fixed, path = "top_p_kegg_medicus.xlsx")

top_p_fixed <- lapply(top_p_kegg_legacy, function(df) {
  df$overlapGenes <- sapply(df$overlapGenes, function(x) paste(x, collapse = ","))
  return(as.data.frame(df)) 
})
writexl::write_xlsx(top_p_fixed, path = "top_p_kegg_legacy.xlsx")


