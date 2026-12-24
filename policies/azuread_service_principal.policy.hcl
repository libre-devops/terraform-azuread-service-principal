# The secure defaults of this module's app registrations and federated credentials. In an HCP Terraform or
# Terraform Enterprise policy set they check every azuread_application_registration and
# azuread_application_federated_identity_credential in a plan, whichever module or block it comes from.
policy {
  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = ">= 3.0.0, < 4.0.0"
    }
  }
}

resource_policy "azuread_application_registration" "single_tenant" {
  enforcement_level = "advisory"

  enforce {
    condition     = attrs.sign_in_audience == "AzureADMyOrg"
    error_message = "Set sign_in_audience to AzureADMyOrg, so that only accounts in your own tenant can sign in to the app. Ignore this if the app is meant for other tenants or personal accounts."
  }
}

resource_policy "azuread_application_registration" "implicit_access_tokens_off" {
  enforcement_level = "advisory"

  enforce {
    # Left out, the argument is null and the flow is off.
    condition     = attrs.implicit_access_token_issuance_enabled == null || attrs.implicit_access_token_issuance_enabled == false
    error_message = "Set implicit_access_token_issuance_enabled to false and use the authorization code flow, so that the sign-in page does not hand access tokens straight to the browser."
  }
}

resource_policy "azuread_application_federated_identity_credential" "token_exchange_audience" {
  enforcement_level = "advisory"

  enforce {
    # Azure US Government and Azure in China have an audience of their own.
    condition = core::anytrue([
      for cloud in ["", "USGov", "China"] : core::toset(attrs.audiences) == core::toset(["api://AzureADTokenExchange${cloud}"])
    ])
    error_message = "Set audiences to api://AzureADTokenExchange alone, with USGov or China at the end in those clouds, so that a token issued for something else cannot be exchanged for this app. Ignore this if the issuer cannot send it."
  }
}
