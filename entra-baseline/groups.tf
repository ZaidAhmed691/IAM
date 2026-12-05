resource "azuread_group" "finance" {
  display_name            = "SG-Finance"                        # fixed naming convention
  description             = "Finance department access"
  security_enabled        = true
  prevent_duplicate_names = true
  owners                  = [data.azuread_user.divya.object_id] # business owner, bg-admin01 removed

  lifecycle {
    ignore_changes = [members] # membership owned by JML (Project 6)
    prevent_destroy = true
  }
}

resource "azuread_group" "hr" {
  display_name            = "SG-HR"
  description             = "HR department access"
  security_enabled        = true
  prevent_duplicate_names = true
  owners                  = [data.azuread_user.priya.object_id] # was ownerless

  lifecycle {
    ignore_changes = [members]
    prevent_destroy = true
  }
}

resource "azuread_group" "it" {
  display_name            = "SG-IT"
  description             = "IT department access"
  security_enabled        = true
  prevent_duplicate_names = true
  owners                  = [data.azuread_user.arjun.object_id]
  members                 = [
    data.azuread_user.arjun.object_id,
    data.azuread_user.meera.object_id,
  ]

  lifecycle {
    ignore_changes = [members] # seeded at creation, then handed to JML
    prevent_destroy = true
  }
}
