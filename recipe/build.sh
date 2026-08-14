#!/bin/bash
#
# CONDA build script variables
#
# $PREFIX The install prefix
# $PKG_NAME The name of the package
# $PKG_VERSION The version of the package
# $PKG_BUILDNUM The build number of the package
#
set -eu -o pipefail
cd $SRC_DIR
mkdir -p $PREFIX/bin/
for i in $(ls); do
    cp -r $i $PREFIX/bin/
done

# Remove temporary / compiled files that should not be shipped in the package
rm -f $PREFIX/bin/tmp.py $PREFIX/bin/__init__.pyc

# Add python shebang to executable scripts under tama_go and copy them to bin.
# Uses a portable shell approach (works on both GNU/Linux and macOS/BSD).
for i in $(find tama_go/ -type f -perm -111); do
    tmp=$(mktemp)
    {
        printf '#!/usr/bin/env python\n\n'
        cat "$i"
    } > "$tmp"
    mv "$tmp" "$i"
    chmod +x "$i"
    cp -r "$i" $PREFIX/bin/
done
