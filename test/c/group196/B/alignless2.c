#include <stdalign.h>
#include <stddef.h>
_Alignas(8) int *p;
_Alignas(4) int *q;
_Alignas(2) char buf[8], *z;
_Alignas(max_align_t) char pool[64];
struct S { _Alignas(16) char c; _Alignas(1)
 int a; int b __attribute__((aligned(2))); } s;
struct { _Alignas(2) char c; double d; } x;
__attribute__((aligned(4))) double g;
_Alignas(4) int h;
double k __attribute__((aligned(4)));
typedef struct S St;
_Alignas(8) St st;
extern _Alignas(2) int ex;
