# 1) Detecta la carpeta de librerías actual y la anterior (Windows)
curr_lib <- .libPaths()[1]                         # p.ej. .../R/win-library/4.5
root_winlib <- dirname(curr_lib)                   # .../R/win-library
all_series <- list.dirs(root_winlib, recursive = FALSE, full.names = TRUE)
prev_lib <- setdiff(all_series, curr_lib)
if (length(prev_lib) == 0) stop("No se encontró carpeta de versión anterior en win-library.")
prev_lib <- prev_lib[which.max(file.info(prev_lib)$mtime)]  # toma la más reciente anterior

message("Librería actual:   ", curr_lib)
message("Librería anterior: ", prev_lib)

# 2) Paquetes que tenías instalados en la versión anterior (excluye base/recommended)
old_pkgs <- rownames(installed.packages(lib.loc = prev_lib))
base_pkgs <- rownames(installed.packages(priority = "base"))
rec_pkgs  <- rownames(installed.packages(priority = "recommended"))
old_user_pkgs <- setdiff(old_pkgs, c(base_pkgs, rec_pkgs))

# 3) Reinstala los que falten en la versión nueva
to_install <- setdiff(old_user_pkgs, rownames(installed.packages()))
if (length(to_install)) {
  options(repos = c(CRAN = "https://cloud.r-project.org"))
  install.packages(to_install, Ncpus = max(1, parallel::detectCores() - 1))
} else {
  message("Todos tus paquetes de usuario ya están instalados en la versión nueva.")
}

