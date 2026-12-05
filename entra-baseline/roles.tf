locals {
  # Built-in role template IDs (the same in every Entra tenant)
  role_ids = {
    user_administrator = "fe930be7-5e62-47db-91af-98c3a49a38b1"
  }
}

# Global Administrator is intentionally NOT managed here (see README).

resource "azuread_directory_role_assignment" "lab_admin_user_admin" {
  role_id             = local.role_ids.user_administrator
  principal_object_id = data.azuread_user.lab_admin.object_id
}
