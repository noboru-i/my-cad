#!/bin/sh
set -eu
cd "$(dirname -- "$0")"
export OPENSCADPATH="$PWD/../lib${OPENSCADPATH:+:$OPENSCADPATH}"
mkdir -p stl
openscad --hardwarnings -o stl/m5stack_badge.stl -o ./m5stack_badge.3mf ./m5stack_badge.scad
