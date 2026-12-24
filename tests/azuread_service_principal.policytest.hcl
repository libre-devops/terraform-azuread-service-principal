policytest {
  targets = ["azuread_service_principal.policy.hcl"]
}

# What the module builds when only the required inputs are given.
resource "azuread_application_registration" "module_defaults" {
  attrs = {
    sign_in_audience                       = "AzureADMyOrg"
    implicit_access_token_issuance_enabled = null
  }
}

resource "azuread_application_registration" "implicit_access_tokens_set_to_false" {
  attrs = {
    sign_in_audience                       = "AzureADMyOrg"
    implicit_access_token_issuance_enabled = false
  }
}

resource "azuread_application_registration" "open_to_every_tenant" {
  expect_failure = true
  attrs = {
    sign_in_audience                       = "AzureADMultipleOrgs"
    implicit_access_token_issuance_enabled = null
  }
}

resource "azuread_application_registration" "implicit_access_tokens_on" {
  expect_failure = true
  attrs = {
    sign_in_audience                       = "AzureADMyOrg"
    implicit_access_token_issuance_enabled = true
  }
}

# What the module builds when only the required inputs are given.
resource "azuread_application_federated_identity_credential" "module_defaults" {
  attrs = {
    audiences = ["api://AzureADTokenExchange"]
  }
}

resource "azuread_application_federated_identity_credential" "us_government" {
  attrs = {
    audiences = ["api://AzureADTokenExchangeUSGov"]
  }
}

resource "azuread_application_federated_identity_credential" "china" {
  attrs = {
    audiences = ["api://AzureADTokenExchangeChina"]
  }
}

resource "azuread_application_federated_identity_credential" "another_audience" {
  expect_failure = true
  attrs = {
    audiences = ["https://example.com"]
  }
}

resource "azuread_application_federated_identity_credential" "no_audience" {
  expect_failure = true
  attrs = {
    audiences = []
  }
}
