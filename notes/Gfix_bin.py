import re
p='bin/cicilang'; t=open(p,encoding='utf-8').read()
C=re.compile(r'<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n',re.S)
new={}
new[1]='''# over; a --local build takes none
# THE WAIT HAS A WORD AND AN END (1.6.214): a build waited in silence as long as the other one lived, an hour at the most. After ten
# seconds it says whose build it waits for, on a terminal, and after $CICILANG_KB_WAIT seconds, 120 with none given, it goes on with
# no store, as --no-kb does, and says so; a wait that the variable names has its words wherever they go
# kb_held is the lock that this run holds, and the traps take that one alone: a build over a copy of the store (kb_open, below) ends
# while another one holds the lock
kb_waited=""; kb_held=""; KBC=""
'''
new[2]='''  kb_held="$1.lock"
  trap 'kb_drop' EXIT; trap 'kb_drop; exit 1' INT TERM HUP
}
# what a run leaves behind: its lock, its copy of the store and the standard input's file
kb_drop() { [ -z "$KBC" ] || rm -rf "$KBC"; [ -z "$kb_held" ] || rm -rf "$kb_held"; [ -z "$sdin" ] || rm -rf "$sdin"; }
kb_free() { rm -rf "$kb_held"; kb_held=""; }
# ... BUILDS SIDE BY SIDE (1.6.196): `make -j4' of twelve files took twice what `make' took, since each build held the lock to its
# end and the others slept. A build that had to wait marks KB.busy; for two minutes after a mark each build takes the lock for the
# time of a copy of the store alone, builds over its copy, beside the others, and at its end puts the copy in the store's place
# where nobody has written the store since -- KB.gen counts the writers -- and where the copy did change. A build that lost that
# race loses its rows, which the store may do, a cache as it is, and never another's; so does one that waits past the cap at its end
kb_gen() { kg=0; [ -f "$KB.gen" ] && read -r kg < "$KB.gen"; case "$kg" in ''|*[!0-9]*) kg=0 ;; esac; }
kb_open() {
  kb_lock "$KB" "this one goes on with no store" || { store="--local"; return; }
  kb_prepare "$KB"; kb_gen
  if [ -n "$kb_waited" ]; then : > "$KB.busy"
  elif [ -f "$KB.busy" ] && [ -n "$(find "$KB.busy" -mmin +2 2>/dev/null)" ]; then rm -f "$KB.busy"; fi
  if [ -f "$KB.busy" ] && [ -f "$KB/data.bin" ]; then
    KBC="$KB.c$$"; rm -rf "$KBC"
    if cp -r "$KB" "$KBC" 2>/dev/null; then store="--embed $KBC"; kb_free; return; fi
    rm -rf "$KBC"; KBC=""   # no room for a copy: the store itself, under the lock
  fi
  echo $((kg + 1)) > "$KB.gen"
}
kb_close() {
  [ -n "$KBC" ] || return 0
  k0=$kg; kb_lock "$KB" "what this one read is not kept" || { rm -rf "$KBC"; KBC=""; return 0; }
  kb_gen
  if [ "$kg" = "$k0" ] && [ -f "$KBC/data.bin" ] && ! { cmp -s "$KB/data.bin" "$KBC/data.bin" && cmp -s "$KB/hexmap.bin" "$KBC/hexmap.bin"; }; then
    echo $((kg + 1)) > "$KB.gen"; mv "$KB" "$KBC.old" && mv "$KBC" "$KB" && rm -rf "$KBC.old"
  fi
  rm -rf "$KBC"; KBC=""; kb_free
'''
new[3]=''
new[4]='''case "$store" in --embed*) mkdir -p "${KB%/*}"; kb_open ;; esac
'''
k=[0]
def f(m): k[0]+=1; return new[k[0]]
t=C.sub(f,t)
def r(a,b):
    global t
    assert t.count(a)==1,(t.count(a),a[:60]); t=t.replace(a,b)
r('if [ "$kw" -ge $((kcap * 5)) ]; then echo "$me: note: the build of process ${lp:-?} holds the store $1 still after $kcap s: this one goes on with no store" >&2; return 1; fi',
  'if [ "$kw" -ge $((kcap * 20)) ]; then echo "$me: note: the build of process ${lp:-?} holds the store $1 still after $kcap s: $2" >&2; return 1; fi')
r('if [ "$kw" = 50 ] &&','if [ "$kw" = 200 ] &&')
open(p,'w',encoding='utf-8').write(t)
