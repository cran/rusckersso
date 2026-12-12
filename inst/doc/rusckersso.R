## ----include = FALSE----------------------------------------------------------
knitr::opts_chunk$set(collapse = TRUE, comment = "#>")

## ----setup--------------------------------------------------------------------
library(rusckersso)

## ----eval = FALSE-------------------------------------------------------------
# server <- function(input, output, session) {
#   id <- hosted_identity(session)
#   if (is.null(id)) {
#     # nobody is signed in (a public app), or the headers are not enabled
#   }
# }

## -----------------------------------------------------------------------------
session <- list(request = list(
  HTTP_X_SP_USERID          = "ana",
  HTTP_X_SP_USERGROUPS      = "fiscal,obras",
  HTTP_X_RUSCKER_USER_EMAIL = "ana@example.org",
  HTTP_X_RUSCKER_USER_ROLES = "fiscal:analista,fiscal:gestor"
))

id <- hosted_identity(session)
id

## -----------------------------------------------------------------------------
has_group(id, "fiscal")
has_role(id, "fiscal", "gestor")
has_role(id, "obras", "gestor")
roles(id, "fiscal")

## -----------------------------------------------------------------------------
profile <- if (has_role(id, "fiscal", "gestor")) {
  "manager"
} else if (has_group(id, "fiscal")) {
  "analyst"
} else {
  "visitor"
}
profile

## -----------------------------------------------------------------------------
client <- sso_client(
  issuer        = "https://portal.example.org",   # the portal's address
  client_id     = "my-app",
  client_secret = "from-an-environment-variable", # never in the code
  redirect_uri  = "https://app.example.org/"      # exactly as registered
)
client

## ----eval = FALSE-------------------------------------------------------------
# # 1. When the person asks to sign in:
# start <- sso_start(client)
# start$url      # send the browser to this address
# start$pending  # keep these three values until the person comes back
# 
# # 2. When the portal sends the person back to redirect_uri:
# id <- sso_finish(client, session$clientData$url_search, start$pending)
# id$sub         # the person's permanent id on the portal

## -----------------------------------------------------------------------------
pending <- list(state = "what-we-stored", nonce = "n", code_verifier = "v")

tryCatch(
  sso_finish(client, "?code=abc&state=something-else", pending),
  rusckersso_state_mismatch = function(e) "This link is not from your sign-in. Start again."
)

## -----------------------------------------------------------------------------
tryCatch(
  sso_finish(client, "?error=access_denied&state=what-we-stored", pending),
  rusckersso_provider_error = function(e) {
    if (identical(e$error, "access_denied")) {
      "You do not have access to this application."
    } else {
      "The sign-in could not be completed."
    }
  }
)

