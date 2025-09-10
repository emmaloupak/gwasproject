# install.packages("data.table")
library(data.table)
load("C:/Users/emmap/Downloads/UVA/Bergland Rotation/Archive/phenotype_processed.Rdata")
str(pheno)
str(st.dt)
str(phmlw)
str(phml.use)
studies <- fread("C:/studies.tsv")
str(studies)
tstrsplit(names(pheno)[-(1:6)], "_")[[1]]
x <- as.numeric(unique(gsub(pattern = "S", replacement = "", x = tstrsplit(names(pheno)[-(1:6)], "_")[[1]])))
setkey(studies, study_id)
studies[J(x), c("study_id", "doi")]
