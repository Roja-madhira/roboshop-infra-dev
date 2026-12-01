module "component" {
    for_each = var.components
    source = "../../roboshop-component-using-terraform-"
    # source = "git::https://github.com/Roja-madhira/roboshop-component-using-terraform-.git?ref=main"
    project = var.project
    environment = var.environment
    component = each.key
    app_version = each.value.app_version
    rule_priority = each.value.rule_priority
}