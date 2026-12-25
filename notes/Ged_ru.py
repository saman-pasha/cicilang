from Ged import *
p='RULES.md'
m=list(C.finditer(rd(p))); assert len(m)==7,len(m)
o=[None]+[x.group(1) for x in m]; g=[None]+[x.group(2) for x in m]
conf(p,7,'ours')
c=g[6].index("- FUNCTION MULTI-VERSIONING AND APPLE'S BLOCKS"); i=o[6].index("- WHAT FUNCTION MULTIVERSIONING LEAVES")
conf(p,6,g[6][:c]+o[6][i:])
conf(p,5,'')
a="    not shown. A DIFFERENCE"
x=o[4]; k="(`group196/D` vlatype, zerosub.)"; assert x.count(k)==1
conf(p,4,x.replace("  length array's, whose size clang has as zero there. "+k,"  length array's, whose size clang has as zero there. Beside them, a variable length array's bound is compatible with\n  every bound in the check (`ck_unqual/2`), and a conditional of two such pointers has the known bound's type.\n  (`group196/D` vlatype, zerosub, `group196/G` vmtype.)"))
conf(p,3,'both')
conf(p,2,"""  (`<assert.h>` under `-DNDEBUG`); a `-U` takes away a predefined macro and leaves a header free to define it. A HEADER
  INCLUDED SO FAR THAT DEFINES THE NAME ITSELF HAS THE LAST WORD (1.6.196; C17 6.10.3.5): `-DBUFSIZ=4` was 4 after
  `<stdio.h>`, whose `#define BUFSIZ 8192` clang takes, and `-DINT_MAX=4` after `<limits.h>`; a header's `#ifndef N`
  leaves the command line's (`cmdmac1.c` in `test/c/group196/G`). A run with either keeps the C store since 1.6.214:
  each kept read's key holds those of the names that its text asks (`ccl_kb_macros_key/3`, 1.6.161 and 1.6.196, the C
  store's topic), a unit's IR's signature all of them, and a file keeps EIGHT SETS of a command line's macros at
  most (`ccl_kb_room/3`), a ninth taking the oldest's place in one build of eight, by the clock, so that a project with
  a -D of its own for each file writes few reads that nobody asks again; until then each build with a -D read its
  headers again (2.8 s over seven headers of the C library where a run over the store takes 0.5 s). A C++ summary is
  keyed so too (`ccl_sum_file/2`). The driver gate's `-D and -U` check. (0.112, 1.6.196, 1.6.214)
""")
conf(p,1,'ours')
t=rd(p); assert '<<<<<<<' not in t and '>>>>>>>' not in t
