module "rg" {
  #source              = "git::ssh://git@github.com/Codewith-Mohit/tf-root-modules/modules/resource_group"
  source               = "git::https://github.com/Codewith-Mohit/tf-root-modules.git//modules/resource_group"
  resource_group_name = var.resource_group_name
  location            = var.location
}