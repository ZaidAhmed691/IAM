resource "azuread_group" "finance" {
  display_name     = "SG - Finance"
  description      = "Finance department access"
  security_enabled = true
  owners = [
    "12e8d7a4-b654-4b8e-a9e6-e3aed5ab817d",
    "824f5591-c4df-48ba-9a4f-adb655418e7b",
  ]

  # Membership is managed by the JML process (Project 6), not Terraform
  lifecycle {
    ignore_changes = [members]
  }
}

resource "azuread_group" "hr" {
  display_name     = "SG-HR"
  description      = "This security group is for the HR department at the company."
  security_enabled = true
  owners           = []

  lifecycle {
    ignore_changes = [members]
  }
}