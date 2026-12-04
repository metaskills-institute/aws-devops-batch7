# DOP-P01: Network & Access for a Facilities Booking Portal

**AI Tier:** Amber (AI tools allowed as an assistant; declare prompts/outputs in `DECISIONS.md`)  
**Target Region:** `ap-southeast-1` (Singapore)  
**Format:** Pairs (Team of 2)

---

## Real Incident Opener: Capital One (2019)
In March 2019, an external attacker exploited a misconfigured web application firewall (SSRF vulnerability) on an AWS-hosted server, querying the instance metadata service to steal temporary credentials for an overly permissive IAM role (`WAF-Role`). Because that single role could list and read hundreds of S3 buckets across the environment, the attacker exfiltrated personal data on ~100 million individuals. Capital One learned of the breach four months later from an outside researcher and was fined USD $80 million by the OCC.

---

## Client Memo & Requirements (R1–R12)
The estates/facilities office is launching a three-tier booking portal (ALB -> App tier -> RDS PostgreSQL) plus a nightly batch job that exports utilization reports to S3. An external contractor handed over a draft network design and a single shared IAM policy (`starter/day01/iam/draft-shared-policy.json`).

### Task 1: Shared Responsibility Classification (`R1–R12`)
Classify each requirement as **AWS**, **Customer (Us)**, or **Shared**, with a 1-sentence justification:
- **R1:** Physical security and environmental controls of the Singapore data centres hosting our servers.
- **R2:** Patching the hypervisor underlying our Amazon EC2 application instances.
- **R3:** Patching the guest OS (RHEL/Amazon Linux) and Python dependencies on our EC2 instances.
- **R4:** Encrypting booking records at rest in RDS PostgreSQL and S3 using KMS.
- **R5:** Enforcing MFA for all engineers accessing the AWS Management Console.
- **R6:** Ensuring availability of the managed RDS Multi-AZ underlying hardware and storage replication.
- **R7:** Configuring Security Groups so the database tier only accepts TCP 5432 from the App Security Group.
- **R8:** Separating IAM roles so `FacilitiesPortalAppRole` can only read/write `facilities-portal-uploads-*` and cannot access `facilities-nightly-reports-*`.
- **R9:** Ensuring `NightlyReportJobRole` can only write (`s3:PutObject`) to `facilities-nightly-reports-*` and cannot read portal uploads.
- **R10:** Maintaining availability of the S3 service endpoint infrastructure within `ap-southeast-1`.
- **R11:** Configuring VPC Flow Logs and retaining access logs for 90 days for audit compliance.
- **R12:** Ensuring network isolation between different AWS customers' VPCs on shared physical hardware.

### Task 2: Fix & Split IAM Policies
Split `starter/day01/iam/draft-shared-policy.json` into two least-privilege JSON policies inside your submission folder:
- `portal-app-policy.json` (for `FacilitiesPortalAppRole`)
- `nightly-report-policy.json` (for `NightlyReportJobRole`)

Run `bash starter/day01/iam/test_policies.sh <path-to-portal-policy> <path-to-report-policy>` until all **14 assertions PASS**.

### Task 3: Audit Contractor's Draft Network Design (Find All 10 Faults)
Compare the contractor's draft design (`10.20.0.0/16`) below against `reference/aws-security-checklist.md` and document all **10 planted faults**:
1. Only one Availability Zone (`ap-southeast-1a`) used for Public, App, and Data subnets.
2. Public subnet (`10.20.1.0/24`) has `MapPublicIpOnLaunch = false` and no route to `igw-main`.
3. Private App subnet (`10.20.2.0/24`) has a route `0.0.0.0/0 -> igw-main` ("for easy updates").
4. Private Data subnet (`10.20.3.0/24`) has a route `0.0.0.0/0 -> nat-gw-1`.
5. No S3 Gateway VPC Endpoint configured; S3 traffic routes over the public internet.
6. `sg-app` allows inbound TCP `22` (SSH) from `0.0.0.0/0`.
7. `sg-db` allows inbound TCP `5432` from `10.20.0.0/16` (entire VPC CIDR instead of `sg-app`).
8. Custom NACL on App subnet allows inbound TCP `8080` and outbound TCP `5432`, but omits outbound ephemeral ports `1024-65535` for return traffic.
9. `sg-alb` allows HTTP (`80`) without redirecting or enforcing HTTPS (`443`).
10. Resources lack mandatory governance tags (`Project=FacilitiesPortal`, `Environment=Dev`, `Classification=Restricted`).

### Task 4: Build & Prove in AWS (`ap-southeast-1`)
Build the corrected 3-tier VPC across **2 Availability Zones** (`ap-southeast-1a`, `ap-southeast-1b`), attach NAT Gateway, S3 Gateway Endpoint, chained Security Groups, and tags. Run:
1. `VPC_ID=<your-vpc-id> bash starter/day01/vpc/verify_day1_vpc.sh`
2. **AWS VPC Reachability Analyzer** for two paths:
   - Path A: Public subnet ENI -> App subnet ENI on TCP `8080` (**Reachable**)
   - Path B: Internet Gateway -> Data subnet ENI on TCP `5432` (**Not Reachable**)

### Submission Checklist (`submissions/day01/<team-or-name>/`)
- `01-shared-responsibility.md`
- `portal-app-policy.json` & `nightly-report-policy.json`
- `iam-test-output.txt` (showing `14 PASS`)
- `02-network-audit.md` (10 faults documented)
- `vpc-verify-output.txt` & Reachability Analyzer results
- `DECISIONS.md` (pair decisions & AI prompts declared)
