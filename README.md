# multi-source-namespaced-replacements

A small SFDX project for exercising the aer VS Code extension's
`sfdx-project.json` support. It uses all three features the extension reads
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

## Layout

```
sfdx-project.json          packageDirectories + namespace + replacements
config/build-label.txt     replacement source file ("v1.2.3")
force-app/main/default/
  classes/BuildInfo.cls       returns the replaced @@BUILD_LABEL@@ / @@API_TOKEN@@
  classes/WidgetService.cls   uses the namespaced Widget__c / Serial__c
  objects/Widget__c/...       the custom object + Serial__c field
extra-tests/classes/
  BuildInfoTest.cls           asserts the replaced values
  WidgetServiceTest.cls       asserts namespace resolution + a replaced value
```

## Expected behavior

With the extension's `aer.useSfdxProject` setting **on** (the default), the
extension stages the source with replacements applied and points aer at the
staged copy, so **all four tests pass**.

Run the tests from VS Code's Testing view (the **Apex Tests** tree), or with the
inline run/debug CodeLens on a class or method. Watch mode and the Test
Explorer's Debug action apply replacements too.

### Verifying the difference replacements make

Running aer directly against the raw source (no staging) fails the three
replacement-dependent tests, which is expected — it shows the replacements are
actually needed:

```bash
# Raw source: 1 pass, 3 fail (placeholders not substituted)
aer test force-app extra-tests --default-namespace acme
```

Setting `AER_API_TOKEN` before a run changes the value substituted for
`@@API_TOKEN@@` (which would then make `api_token_is_blank_when_env_unset`
fail — by design, to demonstrate `replaceWithEnv`).
