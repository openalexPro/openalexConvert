---
name: openalex-convert
description: Convert an OpenAlex works corpus (Parquet folder from openalexPro and other ecosystem packages) with openalexConvert — to chunked CSL-JSON (corpus_to_csljson), via pandoc to BibTeX, BibLaTeX, docx, markdown, LaTeX, HTML or PDF (corpus_export_via_pandoc, csljson_convert_pandoc), straight into the running Zotero desktop app (corpus_to_zotero, csljson_to_zotero) and read Zotero tags back by OpenAlex ID (zotero_tags). Use when the user wants a .bib file, CSL-JSON, a formatted reference list, the corpus in Zotero or a Zotero collection, to re-export or update works already in Zotero, to screen or tag works in Zotero and get the tags back into R, or asks about the Zotero local API key of openalexConvert.
---

# openalexConvert: corpus to references and Zotero

openalexConvert maps a corpus of OpenAlex works (a Parquet folder, an Arrow
Dataset/Table or a data.frame) to CSL-JSON, and from there to bibliography formats
with pandoc or into Zotero. The package is alpha.

## CSL-JSON

```r
library(openalexConvert)
corpus_to_csljson("my_project")   # my_project/parquet -> my_project/csljson/chunk_1.json, ...
corpus_to_csljson(corpus = "my_project/parquet", output = "refs_json",
                  chunk_size = 10000, overwrite = TRUE)
```

- `project_folder` only sets the defaults `corpus = <project_folder>/parquet` and
  `output = <project_folder>/csljson`.
- `output` is a directory of `chunk_<n>.json` files; it errors if it exists unless
  `overwrite = TRUE` (which deletes it first).
- Each item's `note` starts with `OpenAlex: W…` (Zotero puts it into Extra), followed
  by OA status and citation count. Missing columns become empty fields.

## BibTeX, BibLaTeX and formatted references (pandoc)

```r
# one .bib file from a corpus
corpus_export_via_pandoc(corpus = "my_project/parquet", output = "refs.bib", to = "biblatex")

# from CSL-JSON, any pandoc target
csljson_convert_pandoc("my_project/csljson", output = "bib", to = "bibtex")       # bib/chunk_*.bib
csljson_convert_pandoc("refs.json", output = "refs.pdf", to = "pdf",
                       references_csl = "apa.csl", pdf_engine = "xelatex")
```

- `corpus_export_via_pandoc()`: `to` is `"bibtex"` (default) or `"biblatex"` only;
  it merges the chunks, so `output` is one file. `...` goes to `corpus_to_csljson()`
  (e.g. `chunk_size`).
- `csljson_convert_pandoc()`: `to` is one of `"biblatex"` (default), `"bibtex"`,
  `"docx"`, `"markdown"`, `"latex"`, `"html"`, `"pdf"`. A directory input gives
  `chunk_*.bib` (bib targets) or `references.<ext>` inside `output`; a file input
  writes `output` (extension added if missing). `overwrite = FALSE` by default.
- Needs pandoc and the rmarkdown package (`rmarkdown::pandoc_available()`).

## Zotero

The Zotero desktop app (Zotero 10 or later) must be running. Items go into the
library or collection **selected in Zotero**; select the library itself.

```r
res <- corpus_to_zotero("my_project")    # into collection <my_project> > <parquet>
subset(res, !ok)

corpus_to_zotero(corpus = "my_project/parquet", collection = c("Review 2026", "search_1"),
                 existing = "update", chunk_size = 1000)

csljson_to_zotero("my_project/csljson", existing = "skip", collection = NULL)

tags <- zotero_tags("my_project")        # writes my_project/zotero_tags.parquet
unique(subset(tags, tag == "include")$openalex_id)
```

- `existing`: `"skip"` (default) leaves works whose OpenAlex ID is already in the
  library untouched; `"update"` fills in new metadata and keeps the rest; `"overwrite"`
  replaces all fields. Existing items keep key, notes, attachments and collections.
  The whole library is searched, in all four Extra forms (`OpenAlex: W…`,
  `OpenAlex: https://openalex.org/W…`, `openalex.work_id: W…`, `OpenAlex Work ID: W…`).
- `tags`: data.frame or Parquet path with `openalex_id`, `tag`, optional `type`
  (`0` manual, `1` automatic). `corpus_to_zotero()` uses
  `<project_folder>/zotero_tags.parquet` if it exists; `csljson_to_zotero()` writes
  none by default.
- `collection`: a path, nested from the library's top level; created if missing,
  reused if present. `NULL` puts works only into what is selected.
- `zotero_tags(project_folder, output, url)` reads the tags of the whole selected
  library; rows of other libraries in `output` are kept.
- Other arguments: `url = "http://127.0.0.1:23119"`, `timeout = 3600` (seconds per
  file), `method = "web"` is not implemented and errors.
- Return value: one row per file with `ok`, `n_items`, `n_skipped`, `n_updated`,
  `n_tagged`, `message`.

## Zotero local API key

Plain imports need no key. `existing = "update"`/`"overwrite"`, `tags` and
`collection` write through Zotero's local API and need one. The setting `api_key`
holds the name of the keyring entry (default `API_zotero_local`):

```r
keyring::key_set("API_zotero_local")
openalexEcosystemCore::eco_set("openalexConvert", api_key = "my_zotero_entry")
openalexEcosystemCore::eco_key("openalexConvert")
```

Without a key Zotero shows a dialog; choose **Always Allow** (a key allowed once
works for one write only). `ZOTERO_LOCAL_API_KEY` is no longer read.

## Pitfalls

- Zotero slows down as the library grows (about 17 works/s at 440 items, 6 at 4400);
  100000 works take hours to more than a day. Keep `chunk_size` at about 1000 and
  restart Zotero every few files.
- New items also land in the collection selected in Zotero; select the library.
- `corpus_export_via_pandoc()` does not pass `overwrite` to pandoc: remove an
  existing `output` first.
- Arguments were renamed (STANDARD P10): `project_folder`, not `project_dir`.
- Only `bibtex`/`biblatex` in `corpus_export_via_pandoc()`; for docx, PDF and the
  like, call `corpus_to_csljson()` and then `csljson_convert_pandoc()`.

## Related skills

- `openalex-export-references`: the export task in the ecosystem workflow.
- `openalex-build-corpus`, `openalex-snowball-search`, `openalex-add-other-sources`:
  build the corpus to export.
- `openalex-start`: overview of the ecosystem.
- `openalex-ecosystemcore`: settings, keyring entries and installing skills.
