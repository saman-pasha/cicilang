#!/bin/bash
# only.sh TREE 'WORDS|WORDS' -- the driver gate's checks whose title holds one of the words, over TREE itself (do not edit it meanwhile)
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; T=$(cd "$1" && pwd)
. $S/m/env.sh $T.gate; . $S/ci/exports.sh; cd $T; DRIVER_ONLY="$2" bash test/driver.sh < /dev/null 2>&1 | grep -v '^SKIP'
