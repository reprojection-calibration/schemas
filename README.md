# schemas

The SQL and protobuf schemas shared by the Reprojection calibration library and thirdparty apps.

## Checks

CI runs the checks in Docker. Run them locally with:

```bash
./building/local/build_image.sh --stage code-checks
./building/local/build_image.sh --stage version-check
```

The version check compares your changes with the last release, so run `git fetch --tags` and `git add` new files first.

## Release

Change the version in `VERSION`. When that is merged to `main`, CI creates the tag and the release.

- **Major:** an existing table, trigger or query changes, a file is removed or renamed, or a proto change is breaking.
- **Minor:** a file is added, or a proto change is not breaking.
- **Patch:** only comments or whitespace change.
