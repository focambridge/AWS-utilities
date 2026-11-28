#!/bin/bash

# Display a start message
echo "Starting to check roles for 'lambda:GetFunction' permissions..."

# Loop through all roles
for role in $(cat all_roles.txt); do
  echo "Checking role: $role"

  # Flag to track if 'lambda:GetFunction' is found
  found=false

  # Check inline policies
  inline_policies=$(aws iam list-role-policies --role-name $role --query "PolicyNames" --output text)

  for policy in $inline_policies; do
    echo "  - Checking inline policy: $policy"
    policy_doc=$(aws iam get-role-policy --role-name $role --policy-name $policy --query "PolicyDocument.Statement" --output json)

    if echo $policy_doc | grep -q '"Action": "lambda:GetFunction"'; then
      echo "    => 'lambda:GetFunction' found in inline policy for role: $role"
      found=true
      break
    fi
  done

  # Check managed policies if not found in inline policies
  if [ "$found" = false ]; then
    attached_policies=$(aws iam list-attached-role-policies --role-name $role --query "AttachedPolicies[*].PolicyArn" --output text)

    for policy_arn in $attached_policies; do
      echo "  - Checking managed policy: $policy_arn"
      policy_doc=$(aws iam get-policy-version --policy-arn $policy_arn --version-id $(aws iam get-policy --policy-arn $policy_arn --query "Policy.DefaultVersionId" --output text) --query "PolicyVersion.Document.Statement" --output json)

      if echo $policy_doc | grep -q '"Action": "lambda:GetFunction"'; then
        echo "    => 'lambda:GetFunction' found in managed policy for role: $role"
        found=true
        break
      fi
    done
  fi

  # Report if GetFunction permission was not found
  if [ "$found" = false ]; then
    echo "    => No 'lambda:GetFunction' permission found for role: $role"
  fi
done

echo "Finished checking roles."
