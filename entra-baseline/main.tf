resource "azuread_group" "tf_test" {
  display_name     = "SG-TF-Test"
  description      = "First group deployed with Terraform"
  security_enabled = true
  owners           = [data.azuread_client_config.current.object_id]
}

output "group_object_id" {
  value = azuread_group.tf_test.object_id
}