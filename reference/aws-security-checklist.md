# AWS VPC & IAM Security Checklist (Metaskills Baseline)

## IAM Least Privilege
- [ ] Zero wildcard actions (`s3:*`, `ec2:*`) in customer-managed workload policies.
- [ ] Zero wildcard resources (`"Resource": "*"`) where bucket/table ARNs can be scoped.
- [ ] Separate IAM role per workload component (no shared roles across web portal and batch jobs).
- [ ] MFA enforced for all human IAM Identity Center (SSO) users; zero long-lived IAM user access keys.

## VPC & Network Isolation
- [ ] Multi-AZ deployment across at least two Availability Zones (`ap-southeast-1a`, `ap-southeast-1b`).
- [ ] Public subnets contain only internet-facing Load Balancers and NAT Gateways.
- [ ] Private App subnets route outbound internet traffic via NAT Gateway (`nat-`), never directly to `igw-`.
- [ ] Private Data subnets have NO route to `igw-` or `nat-` (isolated tier).
- [ ] S3 Gateway VPC Endpoint attached to private route tables so S3 traffic never traverses the public internet.
- [ ] No Security Group allows inbound SSH (`TCP 22`) from `0.0.0.0/0` (use AWS Systems Manager Session Manager).
- [ ] Security Group chaining enforced (`sg-alb` -> `sg-app` -> `sg-db`), never entire VPC CIDR blocks.
- [ ] Stateless NACLs explicitly allow both inbound ports AND outbound ephemeral return ports (`1024-65535`).
- [ ] Mandatory governance tags applied (`Project`, `Environment`, `Classification`).
