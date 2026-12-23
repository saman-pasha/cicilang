#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include "sym2.h"
#pragma GCC visibility push(hidden)
#include "sym2b.h"
int phid(int x) { return x; }
int pobj = 1; extern int pext; static int pst = 3;
#pragma GCC visibility push(default)
int pdef(int x) { return x; }
#pragma GCC visibility pop
int phid2[2] = {1, 2};
__attribute__((visibility("default"))) int pdef2 = 2;
#pragma GCC visibility pop
_Pragma("GCC visibility push(hidden)") int qhid; _Pragma("GCC visibility pop") int qdef;
#define HIDE _Pragma("GCC visibility push(hidden)")
HIDE int mhid;
#pragma GCC visibility pop
__attribute__((visibility("hidden"))) int hid(int x) { return x; }
__attribute__((visibility("default"))) int def(int x) { return x; }
__attribute__((visibility("hidden"))) int ghid = 4;
__attribute__((visibility("protected"))) int prot(int x) { return x; }
[[gnu::visibility("hidden")]] int bhid(int x) { return x; }
__attribute__((visibility("hidden"))) int early(int x); int early(int x) { return x; }
int hdr1(int x) { return x; } int hdr2(int x) { return x; }
int pext = 9; int plain(int x) { return x; }
[[clang::internal_linkage]] int il(int x) { return x; }
__attribute__((internal_linkage)) int ilo = 2;
__attribute__((visibility("hidden"))) __thread int thid = 1;
#define P(N) printf(#N " %d\n", dlsym(RTLD_DEFAULT, #N) != 0)
int main(void) { P(phid); P(pobj); P(pext); P(pst); P(pdef); P(phid2); P(pdef2); P(qhid); P(qdef); P(mhid); P(hid); P(def); P(ghid); P(prot); P(bhid); P(early);
    P(hdr1); P(hdr2); P(plain); P(il); P(ilo); P(thid);
    return phid(0) + pobj + pext + pst + phid2[1] + hid(0) + ghid + bhid(0) + early(0) + il(0) + ilo + thid + qhid + mhid - 23; }
