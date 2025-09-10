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

### EL attempting merges
mytable = merge(names(pheno){-(1-6)]}, studies[J(x), c("study_id", "doi")], by=0, all=TRUE)
str(mytable)

### investigating Rdata file
load("C:/EL Harddrive/UVA Harddrive/Bergland Rotation/.RData")
mysterydata <- ("C:/EL Harddrive/UVA Harddrive/Bergland Rotation/.RData")
str(mysterydata)

### nunez spreadsheets
library(readxl)
Table_S8_phenotypes_and_doi <- read_excel("C:/EL Harddrive/UVA Harddrive/Bergland Rotation/Table S8.phenotypes.and.doi.xlsx")
Table_S9_Wideform_Phenotype_data <- read_excel("C:/EL Harddrive/UVA Harddrive/Bergland Rotation/Table S9.Wideform Phenotype data.xlsx")
nunez.pheno.doi <- Table_S8_phenotypes_and_doi
nunez.pheno <- Table_S9_Wideform_Phenotype_data
rm(Table_S8_phenotypes_and_doi)
rm(Table_S9_Wideform_Phenotype_data)
data.all_pheno_15_07_24_filtered <- readRDS("C:/EL Harddrive/UVA Harddrive/Bergland Rotation/data.all_pheno_15_07_24_filtered.rds")
str(data.all_pheno_15_07_24_filtered)

