# AWS-utilities

Small shell utilities for working with AWS.

## find_permissions.sh

Checks a list of IAM roles to see which ones grant `lambda:GetFunction`.

For each role name in `all_roles.txt`, the script:

1. Checks each of the role's inline policies.
2. If the permission is not found there, checks the default version of each attached managed policy.
3. Prints whether `lambda:GetFunction` was found, and in which policy.

### Requirements

- **bash**
- **AWS CLI v2**, configured with credentials that allow these actions: `iam:ListRolePolicies`, `iam:GetRolePolicy`, `iam:ListAttachedRolePolicies`, `iam:GetPolicy` and `iam:GetPolicyVersion`

### Usage

Create `all_roles.txt` in the same folder, with one role name per line. To list every role in the account:

```bash
aws iam list-roles --query "Roles[].RoleName" --output text | tr '\t' '\n' > all_roles.txt
```

Then run:

```bash
./find_permissions.sh
```

### Limitations

The script looks for the exact text `"Action": "lambda:GetFunction"` in each policy document. It will not detect the permission in these cases:

- **Lists:** `Action` is a list, for example `["lambda:GetFunction", "lambda:ListFunctions"]`.
- **Wildcards:** the permission comes from a wildcard such as `lambda:*`, `lambda:Get*` or `*`.

It also does not take into account `Deny` statements, resource restrictions, conditions or permissions boundaries. Treat its results as a first pass, not a full permissions audit. The IAM policy simulator gives a definitive answer for an individual role.

## Licence

MIT. See [LICENSE](LICENSE).
