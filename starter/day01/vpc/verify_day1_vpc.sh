#!/usr/bin/env bash
# Usage: VPC_ID=vpc-xxxxxxxx bash starter/day01/vpc/verify_day1_vpc.sh
set -euo pipefail

: "${VPC_ID:?Set VPC_ID environment variable first (e.g. export VPC_ID=vpc-0123456789abcdef0)}"

echo "=== 1. Checking Active Region ==="
aws configure get region

echo "=== 2. Checking Subnets & Availability Zones (Expect >= 6 subnets across 2 AZs) ==="
aws ec2 describe-subnets --filters "Name=vpc-id,Values=$VPC_ID"   --query "Subnets[*].[Tags[?Key=='Name']|[0].Value,SubnetId,AvailabilityZone,CidrBlock]"   --output table

echo "=== 3. Checking Port 22 Exposure (Expect EMPTY) ==="
aws ec2 describe-security-groups --filters "Name=vpc-id,Values=$VPC_ID"   --query "SecurityGroups[?IpPermissions[?FromPort==\`22\` && IpRanges[?CidrIp=='0.0.0.0/0']]].[GroupId,GroupName]"   --output table

echo "=== 4. Checking S3 Gateway Endpoint (Expect 1 vpce-) ==="
aws ec2 describe-vpc-endpoints --filters "Name=vpc-id,Values=$VPC_ID"   --query "VpcEndpoints[*].[VpcEndpointId,ServiceName,State]"   --output table

echo "=== 5. Checking Route Tables (Verify Data RT has NO igw- or nat-) ==="
aws ec2 describe-route-tables --filters "Name=vpc-id,Values=$VPC_ID"   --query "RouteTables[*].{Name:Tags[?Key=='Name']|[0].Value,Routes:Routes[*].[DestinationCidrBlock,GatewayId,NatGatewayId]}"   --output json
