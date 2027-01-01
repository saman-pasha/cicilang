// ... and each holds what the other held: a local's address goes with it
#include <cstdio>
struct S { const char *n; int k; };
static void swap_(S &a, S &b) noexcept { S t = a; a = b; b = t; }
static S keep = {"none", 0};
static void leave() { char w[4] = "abc"; S s = {w, 1}, t = {"two", 2}; swap_(s, t); keep = t; }
int main() { leave(); std::printf("%s\n", keep.n); return 0; }
