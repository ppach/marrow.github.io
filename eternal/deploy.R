# Render the Eternal book and publish it.
# Run from this directory: Rscript deploy.R          (website only)
#                          Rscript deploy.R --posit  (also update the old Posit Connect Cloud copy, account ppach)
# Requires: bookdown, bslib, downlit, xml2, pandoc; for --posit also rsconnect (>= 1.8) and a saved login
# (rsconnect::connectCloudUser()).
#
# The website is GitHub Pages, served from docs/ on master (marrowwow.com): this script copies the book into
# ../docs/eternal/. Commit and push docs/ to publish it.

# Start from an empty _book/ so nothing from an older build (or the old gitbook layout) is published
unlink("_book", recursive = TRUE)
bookdown::render_book("index.Rmd", "bookdown::bs4_book")   # layout and theme: _output.yml and theme/

# Website: replace docs/eternal/ with the fresh build
site <- "../docs/eternal"
unlink(site, recursive = TRUE)
dir.create(site, recursive = TRUE)
files <- list.files("_book", all.files = TRUE, no.. = TRUE)
file.copy(file.path("_book", setdiff(files, "rsconnect")), site, recursive = TRUE)
message("Copied the book to ", normalizePath(site), ". Commit and push docs/ to publish it.")

if ("--posit" %in% commandArgs(trailingOnly = TRUE)) {
  # rendering wipes _book/, so restore the tracked deployment record. It pins the existing
  # content, so redeploys update it instead of creating a duplicate.
  file.copy("rsconnect", "_book", recursive = TRUE)
  rsconnect::deployApp(
    appDir = "_book",
    appName = "marrow_eternal_compendium",
    appTitle = "Marrow's Eternal Compendium of Dragonslaying",
    account = "ppach",
    server = "connect.posit.cloud",
    launch.browser = FALSE,
    forceUpdate = TRUE
  )
}
