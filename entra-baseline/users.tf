locals {
  domain = "syedzaidahmed691gmail.onmicrosoft.com"
}

# Look up existing users by UPN (data sources only read, never change)
data "azuread_user" "divya" { user_principal_name = "divya.menon@${local.domain}" }
data "azuread_user" "priya" { user_principal_name = "priya.nair@${local.domain}" }
data "azuread_user" "arjun" { user_principal_name = "arjun.kumar@${local.domain}" }
data "azuread_user" "meera" { user_principal_name = "meera.iyer@${local.domain}" }
data "azuread_user" "lab_admin" { user_principal_name = "lab-admin@${local.domain}" }