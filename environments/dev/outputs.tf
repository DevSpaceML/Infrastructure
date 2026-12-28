/* network */
output "subnet_id_list" {
  value = module.network.subnet_id_list
}

output "secgrp_id_list" {
  value = module.network.secgroup_id_list
}

/* certs  */
output "dev_acm_cert_arn" {
  value = module.certs.dev_acm_cert_arn
}

output "dev_acm_cert_validation_options" {
  value = module.certs.dev_acm_cert_validation_options
}

output "domain_names" {
  value = module.certs.domain_names
}

output "appdomain" {
  value = module.certs.appdomain
}
