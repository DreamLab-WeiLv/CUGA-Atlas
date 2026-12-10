library(ICAMS)
library(mSigHdp)
library(cosmicsig)

## DBS signature #####
input_catalog = ICAMS::ReadCatalog(file = '/example/workspace/projects/analysis/Signature/input_vcf/cohort_all_batch_d/output/DBS/Study_cohort_all.DBS78.all')
output_home <- '/example/workspace/projects/analysis/Signature/mSigHdp/new/DBS'
mSigHdp::RunHdpxParallel(input.catalog      = input_catalog,
                         ground.truth.sig   = cosmicsig::COSMIC_v3.2$signature$GRCh38$ID,
                         out.dir            = output_home,
                         CPU.cores          = 2,
                         num.child.process  = 2,
                         seedNumber         = 123,
                         K.guess            = 20,
                         burnin.checkpoint  = TRUE,
                         burnin             = 100,
                         burnin.multiplier  = 2,
                         post.n             = 5,
                         post.space         = 5,
                         multi.types        = FALSE,
                         overwrite          = TRUE,
                         gamma.alpha        = 1,
                         gamma.beta         = 20,
                         cos.merge          = 0.90,
                         confident.prop     = 0.6)

## ID signature #####
input_catalog = ICAMS::ReadCatalog(file = '/example/workspace/projects/analysis/Signature/input_vcf/cohort_all_batch_d/output/ID/Study_cohort_all.ID83.all')
output_home <- '/example/workspace/projects/analysis/Signature/mSigHdp/new/ID'
mSigHdp::RunHdpxParallel(input.catalog      = input_catalog,
                         ground.truth.sig   = cosmicsig::COSMIC_v3.2$signature$GRCh38$ID,
                         out.dir            = output_home,
                         CPU.cores          = 2,
                         num.child.process  = 2,
                         seedNumber         = 123,
                         K.guess            = 20,
                         burnin.checkpoint  = TRUE,
                         burnin             = 100,
                         burnin.multiplier  = 2,
                         post.n             = 5,
                         post.space         = 5,
                         multi.types        = FALSE,
                         overwrite          = TRUE,
                         gamma.alpha        = 1,
                         gamma.beta         = 20,
                         cos.merge          = 0.90,
                         confident.prop     = 0.6)

## SBS signature #####
input_catalog = ICAMS::ReadCatalog(file = '/example/workspace/projects/analysis/Signature/input_vcf/cohort_all_batch_d/output/SBS/Study_cohort_all.SBS96.all')
output_home <- '/example/workspace/projects/analysis/Signature/mSigHdp/new/SBS'
#extract_components_from_clusters <- hdpx:::extract_components_from_clusters
mSigHdp::RunHdpxParallel(input.catalog      = input_catalog,
                         ground.truth.sig   = cosmicsig::COSMIC_v3.2$signature$GRCh38$ID,
                         out.dir            = output_home,
                         CPU.cores          = 2,
                         num.child.process  = 2,
                         seedNumber         = 123,
                         K.guess            = 20,
                         burnin.checkpoint  = TRUE,
                         burnin             = 100,
                         burnin.multiplier  = 2,
                         post.n             = 5,
                         post.space         = 5,
                         multi.types        = FALSE,
                         overwrite          = TRUE,
                         gamma.alpha        = 1,
                         gamma.beta         = 20,
                         cos.merge          = 0.90,
                         confident.prop     = 0.6)
