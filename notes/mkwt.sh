#!/bin/sh
# mkwt.sh AREA : a clone of the base for an area, on branch g196-AREA, with the built modules
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad
for a in "$@"; do
  t=$S/m/wt/$a; [ -d $t/.git ] && { echo "$a stands"; continue; }
  git clone -q $S/m/base $t && git -C $t checkout -q -b g196-$a && cp $S/m/base/library/*.so $t/library/ && cp $S/m/base/module/ccl_uninames.h $S/m/base/module/ccl_xid.h $t/module/ && ln -sfn /root/Projects/GitHub/cocolog/lib/sdk.cicili $t/module/sdk.cicili
  mkdir -p $S/m/out/$a $S/m/scratch/$a; echo "$a made"
done
