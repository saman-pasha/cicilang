/* const objects of static storage that the compiler writes stay globals (1.6.172): an instance's object, which its drop
   writes after main -- a vector's, which owns, and a mutex's, which owns nothing --, a struct that holds one, an own
   pointer's slot and a record with an own field; a plain const array beside them is a constant */
#include <stdio.h>
#include <vector.pl>
#include <mutex.pl>
static const vector<int> sv;
static const mutex<> gm;
typedef struct { vector<int> v; int n; } Hold;
const Hold gh;
static own char *const names[2];
struct R { own char *s; int n; };
static const struct R recs[1];
const int plain[2] = {1, 2};
int main(void) { printf("%d %d %d %d %d\n", (int)len(sv), gh.n, names[0] == 0, recs[0].n, plain[1]); return 0; }
