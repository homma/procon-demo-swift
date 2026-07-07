#!/bin/sh -x

ROOT_DIR=$(dirname $0)/..

cd ${ROOT_DIR}

if [ ! -e GamepadMotionHelpers ]; then
  git clone --depth 1 https://github.com/JibbSmart/GamepadMotionHelpers.git
fi

SDL3_INC="-Xcc -I$(brew --prefix sdl3)/include/"
SDL3_LIB="-Xlinker -L$(brew --prefix sdl3)/lib"
SDL3_OPT="${SDL3_INC} ${SDL3_LIB}"

CLIB_INC="-Xcc -I."
CLIB_OPT=${CLIB_INC}

swift build -c release ${SDL3_OPT} ${CLIB_OPT}
