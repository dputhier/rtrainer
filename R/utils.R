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
##    browser_hint()
#################################################################
#' Print browser instructions when a tutorial starts
#'
#' Called from the setup chunk of each tutorial. Prints, in the R console,
#' how to open the tutorial manually if the browser does not open (the
#' address is the one printed by shiny just below: "Listening on http://...").
#' On Linux, also looks for browser profiles locked by another machine (a
#' common problem with network home directories, e.g. on VDI) and prints
#' the command to remove the stale lock.
#'
#' @return Invisibly, the paths of the stale lock files found (if any).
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

  stale <- character(0)
  if (Sys.info()[["sysname"]] == "Linux") {
    host <- Sys.info()[["nodename"]]
    dirs <- path.expand(file.path("~/.config",
                                  c("opera", "chromium", "google-chrome", "BraveSoftware/Brave-Browser")))
    for (d in dirs) {
      lock <- file.path(d, "SingletonLock")
      target <- Sys.readlink(lock)          # e.g. "V-PJ-47-L-020-7360"
      if (!is.na(target) && nzchar(target)) {
        lock_host <- sub("-[0-9]+$", "", target)
        if (lock_host != host) {
          stale <- c(stale, lock)
          message("## rtrainer: the browser profile '", d, "' is locked by machine '", lock_host, "'.\n",
                  "## If the browser is not running there anymore, unlock it from a terminal with:\n",
                  "##   rm -f ", file.path(d, "Singleton*"))
        }
      }
    }
  }
  message("")
  invisible(stale)
}
