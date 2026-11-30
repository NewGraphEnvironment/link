src <- readLines("tests/testthat/test-yaml_locale.R")
i <- grep("^yaml_reader_refs <- function", src); j <- i + grep("^}", src[i:length(src)])[1] - 1
eval(parse(text = src[i:j]))
L <- paste0('r"', strrep("-", 600), '(read_yaml)', strrep("-", 600), '"')
pos <- c(value = "get(L)", argname = "c(L = 1)", formal_default = "function(p = L) p",
  call_head = "L(p)", ns = "yaml::L(p)", ns3 = "yaml:::L(p)", dollar = "x$L", at = "x@L",
  assign_lhs = "L <- 1", right_assign = "1 -> L", eq_lhs = "L = 1", if_cond = "if (L) 1",
  for_seq = "for (i in L) 1", fn_body = "function() L", lambda = "\\(x) L", index = "x[L]",
  index2 = "x[[L]]", pipe = "x |> f(L)", formula = "~ L", unary = "-L", paren = "(L)",
  brace = "{L}", while_cond = "while (L) break", repeat_body = "repeat {L; break}",
  binop = "L + 1", list_nested = "list(list(L))", namespaced_arg = "f(a = list(b = L))")
res <- vapply(names(pos), function(k) {
  f <- tempfile(fileext = ".R"); writeLines(gsub("L", L, pos[[k]], fixed = TRUE), f)
  r <- tryCatch(yaml_reader_refs(f), error = function(e) paste("ERROR", conditionMessage(e)))
  if (length(r) && any(grepl("ERROR", r))) r[1] else if (length(r)) "reported" else "MISSED"
}, "")
print(res)
cat("missed:", sum(res == "MISSED"), "of", length(res), "\n")
fs <- tools::list_files_with_type("R", "code", OS_subdirs = c("unix", "windows"))
cat("R/ hits:", length(unlist(lapply(fs, yaml_reader_refs))), "\n")
