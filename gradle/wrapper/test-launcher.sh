#!/bin/sh
# Copyright 2026 the original authors.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Verify the wrapper's Java handoff without starting Gradle.
set -eu
shell=$(command -v "${1:-sh}")
tmp=$(mktemp -d "${TMPDIR:-/tmp}/gradlew.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
tmp=$(cd -P "$tmp" && pwd)
mkdir -p "$tmp/project" "$tmp/other/project" "$tmp/jdk/bin" "$tmp/tools"
cp "$(dirname "$0")/../../gradlew" "$tmp/project/gradlew"
ln -s project/gradlew "$tmp/link"
for tool in uname ls expr dirname basename tr xargs sed; do
    ln -s "$(command -v "$tool")" "$tmp/tools/$tool"
done
# POSIX xargs invokes an external echo by default.
for echo_cmd in /bin/echo /usr/bin/echo; do
    if [ -x "$echo_cmd" ]; then
        ln -s "$echo_cmd" "$tmp/tools/echo"
        break
    fi
done
cat > "$tmp/jdk/bin/java" <<'EOF'
#!/bin/sh
set -eu
[ "$PWD" = "$ROOT" ]
[ "$CDPATH" = "$ROOT/other" ]
jar=
for arg do
    case "$arg" in
        */gradle/wrapper/gradle-wrapper.jar) jar=$arg ;;
    esac
done
if [ "$jar" != "$ROOT/project/gradle/wrapper/gradle-wrapper.jar" ]; then
    echo "Unexpected wrapper JAR path" >&2
    exit 1
fi
while [ "$#" -gt 3 ]; do shift; done
[ "$#" = 3 ] && [ "$1" = 'task with spaces' ] && [ -z "$2" ] && [ "$3" = '-q' ] || exit 1
echo passed
EOF
chmod +x "$tmp/jdk/bin/java"

cd "$tmp"
for launcher in ./project/gradlew "$tmp/project/gradlew" project/gradlew ./link; do
    result=$(env -i ROOT="$tmp" PATH="$tmp/tools" JAVA_HOME="$tmp/jdk" \
        CDPATH="$tmp/other" "$shell" "$launcher" 'task with spaces' '' -q)
    [ "$result" = passed ] || exit 1
done
echo 'PASS wrapper paths and arguments'
