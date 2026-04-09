terraform {
  cloud {
    organization = "daisy-test-org" 

    workspaces {
      name = "azure-keyvault-migration-lab" 
    }
  }

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}