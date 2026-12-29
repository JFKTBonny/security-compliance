# Checks a Terraform plan exported with `terraform show -json`.
# Scope: resources declared in the root module.
package main

required_tags := {"Owner", "Environment"}

admin_ports := {22, 3389}

public_access_settings := {
	"block_public_acls",
	"block_public_policy",
	"ignore_public_acls",
	"restrict_public_buckets",
}

# Resources that will exist after the plan is applied.
planned contains resource if {
	some resource in input.resource_changes
	resource.mode == "managed"
	resource.change.after != null
}

deny contains msg if {
	some bucket in planned
	bucket.type == "aws_s3_bucket"
	not has_public_access_block(bucket)
	msg := sprintf("%s: S3 bucket has no aws_s3_bucket_public_access_block", [bucket.address])
}

deny contains msg if {
	some block in planned
	block.type == "aws_s3_bucket_public_access_block"
	some setting in public_access_settings
	object.get(block.change.after, setting, false) != true
	msg := sprintf("%s: %s must be true", [block.address, setting])
}

deny contains msg if {
	some bucket in planned
	bucket.type == "aws_s3_bucket"
	tags := object.get(bucket.change.after, "tags_all", {})
	some tag in required_tags
	not tags[tag]
	msg := sprintf("%s: missing required tag %s", [bucket.address, tag])
}

deny contains msg if {
	some rule in planned
	rule.type == "aws_vpc_security_group_ingress_rule"
	open_to_internet(rule.change.after)
	some port in admin_ports
	covers_port(rule.change.after, port)
	msg := sprintf("%s: port %d must not be open to the internet", [rule.address, port])
}

has_public_access_block(bucket) if {
	some resource in input.configuration.root_module.resources
	resource.type == "aws_s3_bucket_public_access_block"
	some reference in resource.expressions.bucket.references
	reference == sprintf("%s.%s", [bucket.type, bucket.name])
}

open_to_internet(rule) if rule.cidr_ipv4 == "0.0.0.0/0"

open_to_internet(rule) if rule.cidr_ipv6 == "::/0"

covers_port(rule, _) if rule.ip_protocol == "-1"

covers_port(rule, port) if {
	rule.from_port <= port
	rule.to_port >= port
}
