#################################################################
##    set_verbosity
#################################################################
#' Set the verbosity level for the rtrainer package
#'
#' This function sets the verbosity level for the rtrainer package,
#' which controls the amount of information that is printed to the console by
#' the \code{\link{print_msg}} function. The verbosity level can be set to
#'  any non-negative integer, with higher values indicating more detailed output.
#'  By default, the verbosity level is set to 1.
#'
#' @param verbosity_value A non-negative integer indicating the verbosity level to be set.
#'
#' @return NULL
#'
#' @export
#'
#' @examples
#' # Set verbosity level to 2
#' set_verbosity(2)
#'
#' # Set verbosity level to 0
#' set_verbosity(0)

# 0 : No message
# 1 : Display only INFO type message
# 2 : Display both INFO and DEBUG type message

set_verbosity <- function(verbosity_value) {
  if (!is.null(verbosity_value) &
      verbosity_value >= 0 & is.numeric(verbosity_value)) {
    options(rtrainer_verbosity = verbosity_value)
  }
}

#################################################################
##    get_verbosity()
#################################################################
#' Get the current verbosity level.
#'
#' This function get the verbosity level of the rtrainer package which
#' controls the amount of information that is printed to the console by
#' the \code{\link{print_msg}} function.
#'
#'
#' @return A vector
#'
#' @export
#'
#' @examples
#' get_verbosity()
#'

get_verbosity <- function() {
  if (is.null(unlist(options()["rtrainer_verbosity"]))) {
    options(rtrainer_verbosity = 1)
  }
  return(options()$rtrainer_verbosity)
}

#################################################################
##    print_msg
#################################################################
#' Print a message based on the level of verbosity
#'
#' @param msg The message to be printed
#' @param msg_type The type of message, one of "INFO", "DEBUG", or "WARNING"
#'
#' @return None
#'
#' @export
#' @examples
#' opt_warn <- options()$warn
#' set_verbosity(1)
#' print_msg("Hello world!", "INFO")
#' set_verbosity(3)
#' print_msg("Debugging message", "DEBUG")
#' set_verbosity(0)
#' print_msg("Hello world!", "INFO")
#' print_msg("Debugging message", "DEBUG")
#' options(warn=-1)
#' print_msg("A warning message not displayed", "WARNING")
#' options(warn=opt_warn)
#' @keywords internal
print_msg <-
  function(msg,
           msg_type = c("INFO", "DEBUG", "WARNING", "STOP")) {
    
    msg_type <- match.arg(msg_type)
    
    if (is.null(unlist(options()["rtrainer_verbosity"]))) {
      options(rtrainer_verbosity = 1)
    }
    
    if (msg_type == "DEBUG"){
      if (unname(unlist(options()["rtrainer_verbosity"]) > 1))
        cat(paste("|-- DEBUG : ", msg, "\n"))
      
    }else if (msg_type == "WARNING"){
      warning("|-- WARNING : ", msg, call. = FALSE)
      
    }else if (msg_type == "STOP"){
      stop(paste0("|-- STOP : ", msg), call. = FALSE)
      
    }else{
      if (unname(unlist(options()["rtrainer_verbosity"]) > 0))
        cat(paste("|-- INFO : ", msg, "\n"))
    }
  }

#################################################################
##    set_verbosity
#################################################################
#' Set the verbosity level for the rtrainer package
#'
#' This function sets the verbosity level for the rtrainer package,
#' which controls the amount of information that is printed to the console by
#' the \code{\link{print_msg}} function. The verbosity level can be set to
#'  any non-negative integer, with higher values indicating more detailed output.
#'  By default, the verbosity level is set to 1.
#'
#' @param verbosity_value A non-negative integer indicating the verbosity level to be set.
#'
#' @return NULL
#'
#' @export
#'
#' @examples
#' # Set verbosity level to 2
#' set_verbosity(2)
#'
#' # Set verbosity level to 0
#' set_verbosity(0)

# 0 : No message
# 1 : Display only INFO type message
# 2 : Display both INFO and DEBUG type message

set_verbosity <- function(verbosity_value) {
  if (!is.null(verbosity_value) &
      verbosity_value >= 0 & is.numeric(verbosity_value)) {
    options(rtrainer_verbosity = verbosity_value)
  }
}


#################################################################
##    write_fasta_fragilaria()
#################################################################
#' @title Writes the fragilaria dataset to files
#'
#' @description
#' Writes the fragilaria dataset to files
#'
#' @return The paths to the directory where file have been stored.
#' 
#' @examples
#' write_fasta_fragilaria()
#' @export write_fasta_fragilaria
#' 
write_fasta_fragilaria <- function(dir_path=NULL){
  if(is.null(dir_path)){
    tmp_dir_path <- tempdir()
    tmp_dir_path <- file.path(tmp_dir_path, "fragilaria")
  }
  
  dir.create(tmp_dir_path, recursive = TRUE)
  
  data(fragilaria, package = "bioseq")
  fra_data <- bioseq::read_fasta(fragilaria)
  
  
  for(seq in names(fra_data)){
    bioseq::write_fasta(fra_data[seq], 
                        file = file.path(tmp_dir_path, 
                                         paste0(gsub("[^A-Za-z0-9\\-\\._]", "_", seq), 
                                                ".fasta")), 
                        block_length = 80)
  }
  
  return(tmp_dir_path)
}


#################################################################
##    find_stale_browser_locks() (internal)
#################################################################
# Look for Chromium-based browser profiles (Opera, Chromium, Chrome, Brave)
# locked by another machine. This happens with network home directories
# (e.g. VDI): the profile is shared between machines and a browser left
# open (or killed) on machine A prevents the browser from starting on
# machine B. The lock is a symlink 'SingletonLock' -> '<hostname>-<pid>'.
# Returns a named character vector: names are profile directories,
# values are the hostnames holding the lock.
find_stale_browser_locks <- function() {
  stale <- character(0)
  if (Sys.info()[["sysname"]] != "Linux") return(stale)
  # compare short host names (nodename may or may not include the domain)
  host <- sub("\\..*", "", Sys.info()[["nodename"]])
  dirs <- path.expand(file.path("~/.config",
                                c("opera", "chromium", "google-chrome",
                                  "BraveSoftware/Brave-Browser")))
  for (d in dirs) {
    target <- Sys.readlink(file.path(d, "SingletonLock"))
    if (!is.na(target) && nzchar(target)) {
      lock_host <- sub("-[0-9]+$", "", target)
      if (sub("\\..*", "", lock_host) != host) stale[d] <- lock_host
    }
  }
  stale
}

#################################################################
##    browser_hint()
#################################################################
#' Print browser instructions when a tutorial starts
#'
#' Called from the setup chunk of each tutorial. Prints, in the R console,
#' how to open the tutorial manually if the browser does not open (the
#' address is the one printed by shiny just below: "Listening on http://...").
#' On Linux, also warns when a browser profile is locked by another machine
#' (a common problem with network home directories, e.g. on VDI) and
#' suggests \code{\link{unlock_browser}}.
#'
#' @return Invisibly, a named character vector of the locked profile
#' directories (values are the machines holding the lock).
#'
#' @export
#'
#' @examples
#' browser_hint()
browser_hint <- function() {
  message("\n",
          "## rtrainer: if the tutorial does not open in your browser (or 'Open in browser' does nothing),\n",
          "## copy the address shown below after 'Listening on' (http://127.0.0.1:...)\n",
          "## and paste it into the address bar of your web browser (Firefox, Chromium...).")
  stale <- find_stale_browser_locks()
  for (d in names(stale)) {
    message("## rtrainer: the browser profile '", d, "' is locked by machine '", stale[[d]], "'.")
  }
  if (length(stale) > 0) {
    message("## If the browser is not running on that machine anymore, stop this tutorial (Esc or Ctrl+C)\n",
            "## and unlock the browser with the following R command, then restart the tutorial:\n",
            "##   rtrainer::unlock_browser()")
  }
  message("")
  invisible(stale)
}

#################################################################
##    unlock_browser()
#################################################################
#' Unlock browser profiles locked by another machine
#'
#' With network home directories (e.g. VDI), a browser left open (or killed)
#' on another machine keeps its profile locked, and the browser silently
#' refuses to start (the tutorial 'Open in browser' button does nothing).
#' This function removes the lock files (\code{SingletonLock},
#' \code{SingletonCookie}, \code{SingletonSocket}) of the Opera, Chromium,
#' Chrome and Brave profiles locked by \strong{another} machine. Only these
#' three files are removed (no wildcard); locks held by the current machine
#' are left untouched. Linux only.
#'
#' @return Invisibly, the paths of the removed files.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' unlock_browser()
#' }
unlock_browser <- function() {
  stale <- find_stale_browser_locks()
  if (length(stale) == 0) {
    message("No browser profile locked by another machine was found.")
    return(invisible(character(0)))
  }
  removed <- character(0)
  for (d in names(stale)) {
    files <- file.path(d, c("SingletonLock", "SingletonCookie", "SingletonSocket"))
    # Sys.readlink() also detects dangling symlinks (file.exists() does not)
    present <- files[file.exists(files) | (!is.na(Sys.readlink(files)) & nzchar(Sys.readlink(files)))]
    unlink(present)
    removed <- c(removed, present)
    message("Unlocked '", d, "' (was locked by machine '", stale[[d]], "').")
  }
  invisible(removed)
}
