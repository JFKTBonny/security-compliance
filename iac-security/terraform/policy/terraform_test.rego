package main_test

import data.main

resource(type, after) := {
	"address": sprintf("%s.test", [type]),
	"mode": "managed",
	"type": type,
	"name": "test",
	"change": {"after": after},
}

plan(resources, config) := {
	"resource_changes": resources,
	"configuration": {"root_module": {"resources": config}},
}

tags := {"Owner": "platform", "Environment": "dev"}

block_config := {
	"type": "aws_s3_bucket_public_access_block",
	"expressions": {"bucket": {"references": ["aws_s3_bucket.test.id", "aws_s3_bucket.test"]}},
}

all_blocked := {
	"block_public_acls": true,
	"block_public_policy": true,
	"ignore_public_acls": true,
	"restrict_public_buckets": true,
}

ingress(cidr, from, to) := resource("aws_vpc_security_group_ingress_rule", {
	"cidr_ipv4": cidr,
	"from_port": from,
	"to_port": to,
	"ip_protocol": "tcp",
})

test_compliant_bucket_allowed if {
	count(main.deny) == 0 with input as plan(
		[
			resource("aws_s3_bucket", {"tags_all": tags}),
			resource("aws_s3_bucket_public_access_block", all_blocked),
		],
		[block_config],
	)
}

test_bucket_without_block_denied if {
	count(main.deny) == 1 with input as plan([resource("aws_s3_bucket", {"tags_all": tags})], [])
}

test_partial_block_denied if {
	partial := object.union(all_blocked, {"block_public_policy": false})
	count(main.deny) == 1 with input as plan([resource("aws_s3_bucket_public_access_block", partial)], [])
}

test_missing_tags_denied if {
	count(main.deny) == 2 with input as plan([resource("aws_s3_bucket", {"tags_all": null})], [block_config])
}

test_public_ssh_denied if {
	count(main.deny) == 1 with input as plan([ingress("0.0.0.0/0", 22, 22)], [])
}

test_all_protocols_denied if {
	rule := resource("aws_vpc_security_group_ingress_rule", {"cidr_ipv6": "::/0", "ip_protocol": "-1"})
	count(main.deny) == 2 with input as plan([rule], [])
}

test_private_ssh_allowed if {
	count(main.deny) == 0 with input as plan([ingress("10.0.0.0/8", 22, 22)], [])
}

test_public_https_allowed if {
	count(main.deny) == 0 with input as plan([ingress("0.0.0.0/0", 443, 443)], [])
}

test_deleted_resource_ignored if {
	count(main.deny) == 0 with input as plan([resource("aws_s3_bucket", null)], [])
}
