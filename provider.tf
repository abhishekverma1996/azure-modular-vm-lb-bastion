# Provider + remote-state configuration (ROOT).
# - azurerm 4.x
# - Remote state: Azure Storage (state locking free milta hai)
#   Local state chahiye to backend block comment kar do.
terraform {
  required_version = ">= 1.5"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {
    # values CI/env se aati hain (-backend-config) — isko yahan hardcode mat karo
  }
}

provider "azurerm" {
  features {}
}
