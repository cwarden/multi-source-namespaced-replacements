# multi-source-namespaced-replacements

A small SFDX project for exercising the aer VS Code extension's
`sfdx-project.json` support. It uses all five features the extension reads
from `sfdx-project.json`:

- **Multiple package directories** — `force-app` (default) and `extra-tests`.
  The test classes live in `extra-tests` and exercise implementation classes in
  `force-app`, so both directories must be loaded together.
- **A default namespace** — `acme`. `WidgetService` / `WidgetServiceTest`
  reference the custom object `Widget__c` and field `Serial__c` by their local
  names; the namespace resolves them to `acme__Widget__c` / `acme__Serial__c`.
- **Replacements** — two entries in `sfdx-project.json`:
  - `@@BUILD_LABEL@@` → contents of `config/build-label.txt` (`v1.2.3`) via
    `replaceWithFile`.
  - `@@API_TOKEN@@` → the `AER_API_TOKEN` environment variable via
    `replaceWithEnv` (blank when unset, thanks to `allowUnsetEnvVariable`).
- **Unpackaged metadata** — `unpackagedMetadata` on the `force-app` package
  directory points at `unpackaged`, which holds the `Widget_Admin` permission
  set and the `ManageWidgets` custom permission it enables. This metadata isn't
  part of the package, but it's loaded alongside the package source so the tests
  can run against it.
- **Apex test access** — `apexTestAccess.permissionSets` lists `Widget_Admin`,
  which the extension assigns to the test user (aer's `--assign-perms`). That
  grants `ManageWidgets`, which `WidgetService.deleteWidget` requires.

## Layout

```
sfdx-project.json          packageDirectories + namespace + replacements
                           + unpackagedMetadata + apexTestAccess
config/build-label.txt     replacement source file ("v1.2.3")
force-app/main/default/
  classes/BuildInfo.cls       returns the replaced @@BUILD_LABEL@@ / @@API_TOKEN@@
  classes/WidgetService.cls   uses the namespaced Widget__c / Serial__c;
                              deleteWidget requires the ManageWidgets permission
  objects/Widget__c/...       the custom object + Serial__c field
unpackaged/main/default/     unpackagedMetadata (not part of the package)
  customPermissions/ManageWidgets    custom permission WidgetService checks
  permissionsets/Widget_Admin        grants ManageWidgets; assigned via apexTestAccess
extra-tests/classes/
  BuildInfoTest.cls           asserts the replaced values
  WidgetServiceTest.cls       asserts namespace resolution + a replaced value
  WidgetAdminTest.cls         asserts the assigned permission grants ManageWidgets
```

## Expected behavior

With the extension's `aer.useSfdxProject` setting **on** (the default), the
extension stages the source with replacements applied, loads the unpackaged
metadata, assigns `Widget_Admin` to the test user, and points aer at the staged
copy, so **all six tests pass**.

Run the tests from VS Code's Testing view (the **Apex Tests** tree), or with the
inline run/debug CodeLens on a class or method. Watch mode and the Test
Explorer's Debug action apply replacements too.

### Verifying the difference these features make

Running aer directly against the raw source (no staging, no assigned
permissions) fails the five tests that depend on replacements or on the
assigned permission — expected, since it shows those features are actually
needed:

```bash
# Raw source: 1 pass, 5 fail
# (placeholders not substituted; Widget_Admin not assigned)
aer test force-app extra-tests unpackaged --default-namespace acme
```

The two `WidgetAdminTest` methods fail even when `unpackaged` is loaded, because
`Widget_Admin` is never assigned without `apexTestAccess`. Assign it explicitly
and those two pass, leaving only the three replacement-dependent tests failing
(replacements are applied by staging, which the extension does but a raw `aer`
run does not):

```bash
# 3 pass, 3 fail (only the replacement-dependent tests still fail)
aer test force-app extra-tests unpackaged --default-namespace acme \
  --assign-perms Widget_Admin
```

Setting `AER_API_TOKEN` before a run changes the value substituted for
`@@API_TOKEN@@` (which would then make `api_token_is_blank_when_env_unset`
fail — by design, to demonstrate `replaceWithEnv`).
