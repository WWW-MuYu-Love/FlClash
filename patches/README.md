# Concord patches

This fork carries two patches against the `concord/` submodule, until
upstream takes them. They are not in the submodule's history, so a clean
clone has neither: building without them silently produces a core with
no local-install loopback and no rule-hit counting.

| Patch | Platforms | What it adds |
| --- | --- | --- |
| `concord-usage-rule-hits.patch` | all | Policy, rule, rule payload and hit count on each usage entry, for the traffic page's rankings and rule-hit cards |
| `concord-ios-loopback.patch` | iOS only | The local-install loopback reflect in the tunnel |

Apply them with the script, which skips a patch that is already in the
tree and fails on one that does not apply cleanly:

```bash
tool/apply_concord_patches.sh          # every platform's patch
tool/apply_concord_patches.sh ios      # plus the iOS loopback
```

The `make package*` targets run it for their platform, and CI runs the
same script, so a local package and a CI package carry the same core.
Building by hand (`flutter build`, `dart tool/package.dart` without
make) needs the script run first.
