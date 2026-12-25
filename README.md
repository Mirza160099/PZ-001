# PZ-001 | Linux Security Configuration Audit

**Mirza Saif Baig · Project ZERO · Defensive security portfolio**

An Ubuntu lab showed how to protect existing team notes and keep new files consistent with the same access policy. All six mode checks passed. The test used empty files in a private temporary directory under WSL. No client systems were involved.

## Access policy and findings

The owner maintains the notes. The assigned group can browse the directory and read notes. Other users should have no access.

| Object | Before | Verified after | Why it matters |
| --- | --- | --- | --- |
| Team directory | 0777 | 0750 | Only the owner can create, rename or remove entries under these mode bits. |
| Existing notes | 0666 | 0640 | Group members retain read access and lose write access. Other users lose both. |
| New file | — | 0640 | A creation request of 0666 filtered by umask 0027 meets the policy. |
| New directory | — | 0750 | A creation request of 0777 retains group traversal and removes group write. |

The initial modes would permit unwanted changes if users could reach the directory. The private parent prevented that exposure in this exercise.

## Remediation and verification

1. Restrict the directory first to prevent unwanted changes to its entries. Apply 0640 separately to the existing notes. Changing a directory mode leaves its contents unchanged.
2. Set umask 0027 in the demo shell and create a fresh file and directory. The mask only removes requested permissions and has no retroactive effect.
3. Compare each observed mode with its expected value using GNU stat. The script exits on a mismatch.

Run `bash demo.sh` from this folder on Ubuntu as a regular user. Compare the results with [the recorded run](evidence.txt). The [script](demo.sh) removes its temporary objects on exit. Its umask ends with the script.

## Limits and next steps

This checks mode bits only. Before applying a similar policy to a real share, confirm group ownership, inspect default ACLs and parent permissions, and test effective access with representative accounts. Record original modes for rollback. Verify the creating service's own settings after restart before claiming the policy persists.
