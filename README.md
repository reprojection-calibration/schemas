# schemas

The SQL and protobuf schemas shared by the Reprojection calibration library and thirdparty apps.

## Checks

CI runs the checks in Docker. Run them locally with:

```bash
./building/local/build_image.sh --stage code-checks
```

## Release

Change the version in `VERSION`. When that is merged to `main`, CI creates the tag and the release.
