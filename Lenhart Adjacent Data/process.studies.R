### libraries
  library(data.table)
  library(rjson)
  library(foreach)

### studies
  st <- fromJSON(file="/Users/alanbergland/Documents/GitHub/In2Lt/popGen/privateSNPs/analysis/DGRP_PHENO/studies.json")

  st.dt <- foreach(i=1:length(st))%do%{
    # i <- 20
    tmp <- st[i]
    tmp.dt <- as.data.table(t(unlist(tmp)))
    tmp.dt
  }
  st.dt <- rbindlist(st.dt, fill=T)

### get data from https://github.com/DeplanckeLab/dgrpool/blob/main/RDS/data.all_pheno_15_07_24_filtered.rds
  ph <- readRDS("/Users/alanbergland/Documents/GitHub/In2Lt/popGen/privateSNPs/analysis/DGRP_PHENO/data.all_pheno_15_07_24_filtered.rds")

  phF <- as.data.table(ph[[1]])
  phM <- as.data.table(ph[[2]])
  phMF <- as.data.table(ph[[3]])

  setnames(phF, names(phF)[-1], paste(names(phF)[-1], "_F", sep=""))
  setnames(phM, names(phM)[-1], paste(names(phM)[-1], "_M", sep=""))
  setnames(phMF, names(phMF)[-1], paste(names(phMF)[-1], "_MF", sep=""))

  phm <- merge(phF, phM, by="dgrp", all=T)
  phm <- merge(phm, phMF, by="dgrp", all=T)

### convert wide to long
  phml <- melt(phm, id.vars="dgrp")

  phml[,study_id:=as.numeric(gsub("S", "", tstrsplit(variable, "_")[[1]]))]
  phml[,id:=as.numeric(tstrsplit(variable, "_")[[2]])]
  phml[,sex:=as.character(tstrsplit(variable, "_")[[3]])]

  phml

### how many strains are measured per phenotype?
  phml.ag <- phml[,list(.N, nMeasure=sum(!is.na(value))), list(study_id, id, sex)]
  hist(phml.ag$nMeasure)

### convert line ids
  phml[,line:=as.numeric(tstrsplit(dgrp, "_")[[2]])]
  phml[,line:=paste("line_", line, sep="")]
  phml

### trim based on number of lines phenotyped and
  setkey(phml, study_id, id, sex)
  setkey(phml.ag, study_id, id, sex)
  phml <- merge(phml, phml.ag)

  st.dt[,id:=as.numeric(id)]
  st.dt[,study_id:=as.numeric(study_id)]

  setkey(phml, id, study_id)
  setkey(st.dt, id, study_id)

  phml <- merge(phml, st.dt)
  phml.use <- phml[nMeasure>=100 & is_continuous==T & is_numeric==T]

### get fam
  fam <- fread("/Users/alanbergland/Documents/GitHub/In2Lt/popGen/privateSNPs/analysis/DGRP_PHENO/dgrp2.fam")
  fam

### wide
  phml.use[,value:=as.numeric(value)]
  phmlw <- dcast(data=phml.use, line~variable, measure.var="value")
  dim(phmlw)

### merge
  pheno <- merge(fam, phmlw, by.x="V1", by.y="line")
  names(pheno)[1:10]

### write
  write.table(pheno, sep="\t", col.names=F, row.names=F, quote=F, file="/Users/alanbergland/Documents/GitHub/In2Lt/popGen/privateSNPs/analysis/DGRP_PHENO/dgrp2.pheno.fam")

  jobs <- expand.grid(chr=c(1:5), pheno=c(2:524))
  write.table(jobs, file="/Users/alanbergland/Documents/GitHub/In2Lt/popGen/privateSNPs/analysis/DGRP_PHENO/jobs.txt", quote=F, row.names=F, sep="\t")

### make perms file
  foreach(i=0:100)%do%{
    # i <- 2
    if(i==0) {
      pheno.save <- merge(fam, phmlw, by.x="V1", by.y="line")
      setkey(pheno.save, V1)
      pheno.save <- pheno.save[J(fam$V1)]
      pheno.save[1:10,1:7]
    }

    if(i>0) {
      pheno.save <- merge(fam, phmlw, by.x="V1", by.y="line")
      pheno.save[,V1:=sample(V1)]
      pheno.save[,V2:=V1]
      setkey(pheno.save, V1)
      pheno.save <- pheno.save[J(fam$V1)]
      pheno.save[1:10,1:7]


    }

    write.table(pheno.save, sep="\t", col.names=F, row.names=F, quote=F,
                file=paste("/Users/alanbergland/Documents/GitHub/In2Lt/popGen/privateSNPs/analysis/DGRP_PHENO/perms/dgrp2.pheno.",
                i, ".fam", sep=""))

  }

  jobs <- as.data.table(expand.grid(perm=c(0:100), chr=c(1:5), pheno=c(2:524)))
  jobs[,job:=floor(c(1:dim(jobs)[1])/50)]
  jobs[,.N,job]

  write.table(jobs, file="/Users/alanbergland/Documents/GitHub/In2Lt/popGen/privateSNPs/analysis/DGRP_PHENO/jobs_perm.txt", quote=F, row.names=F, sep="\t")


### save
  save(pheno, phmlw, phml.use, st.dt, file="/Users/alanbergland/Documents/GitHub/In2Lt/popGen/privateSNPs/analysis/DGRP_PHENO/phenotype_processed.Rdata")




head(str(ph[[1]]))
names(ph)
ph[[2]]
