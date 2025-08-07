output "master_public_ips" {
  value       = [for m in module.ec2_masters : m.public_ip]
  description = "Public IPs of all master nodes"
}

output "worker_public_ips" {
  value       = [for w in module.ec2_workers : w.public_ip]
  description = "Public IPs of all worker nodes"
}

