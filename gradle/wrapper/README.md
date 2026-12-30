<!-- SPDX-License-Identifier: Apache-2.0 -->
# Unix wrapper path test

Run `sh gradle/wrapper/test-launcher.sh` from the project root. Pass a shell name
to check another interpreter, for example `sh gradle/wrapper/test-launcher.sh bash`.

The test launches a copy of `gradlew` with two same-named directories, one in
the current directory and one on `CDPATH`. A local stand-in for Java verifies
the wrapper JAR path, working directory, inherited `CDPATH` and argument boundaries.
The test covers relative, absolute and symlink paths without running a build.
