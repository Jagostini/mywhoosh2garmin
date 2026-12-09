# Input : JSON array of Actions artifacts (GET /actions/artifacts).
# Args  : $tags = tag names, $open = head branches of open pull requests.
# Output: ids of the artifacts to delete, one per line.
#
# Kept: every artifact of the newest run on a tag (the official build) and
# every artifact of the newest run on each open PR branch. All else goes.
map(select(.expired | not)) as $a
| ($a
   | map(select(.workflow_run.head_branch as $b | $tags | index($b) != null))
   | map(.workflow_run.id) | max) as $release
| ($open | map(. as $br
     | $a | map(select(.workflow_run.head_branch == $br)) | map(.workflow_run.id) | max)) as $devs
| $a[]
| select((.workflow_run.id as $r | ($r == $release) or ($devs | index($r) != null)) | not)
| .id
