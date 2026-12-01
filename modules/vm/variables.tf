variable "vm_data" {
  type = map(object({
    rg_name        = string
    location       = string
    subnet_id      = string
    vm_size        = string
    admin_username = string
    admin_password = string
  }))
  # NOTE: "sensitive = true" map par nahi lagaya — Terraform sensitive values
  # ko for_each key ke roop mein use nahi karne deta (resource keys expose ho
  # jaati). Production mein passwords yahan hardcode mat karo — Key Vault /
  # random_password se lo (dekho docs/security.md). admin_password ko
  # sensitive rakhne ke liye alag sensitive variable pattern use karo.
}
