.onLoad <- function(libname, pkgname) {
  openalexEcosystemCore::eco_register(
    "openalexConvert",
    api_key = openalexEcosystemCore::eco_setting(
      "API_zotero_local",
      openalexEcosystemCore::eco_is_string,
      "Keyring entry of the Zotero local API key"
    )
  )
}

.onAttach <- function(libname, pkgname) {
  packageStartupMessage(
    "
      This package is in alpha phase and will likely change!

      Use at own risk (as usual)!
    "
  )
}
