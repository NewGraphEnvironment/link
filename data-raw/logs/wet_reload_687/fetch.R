# fetch.R — wet's monthly parts into its cache, before the database is ours
c <- wet::wet_catalog(); p <- c[c$dataset == "discharge/fwa/v1/segment_monthly" & c$scenario == "historical", ]
f <- vapply(seq_len(nrow(p)), function(i) wet:::wet_part_fetch(p[i, ], tools::R_user_dir("wet", "cache")), "")
cat(length(f), "parts,", round(sum(file.size(f)) / 1e9, 2), "GB, md5 right:", sum(tools::md5sum(f) == p$md5), "; built", attr(c, "built"), "\n")
