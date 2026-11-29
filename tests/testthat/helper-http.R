# A stand-in for an httr response, read through mocked status_code() and
# headers() (test-lnk_artifact.R, test-lnk_catalog.R).
fake_response <- function(status, headers = list()) {
  structure(list(status_code = status, headers = headers),
            class = "response")
}
