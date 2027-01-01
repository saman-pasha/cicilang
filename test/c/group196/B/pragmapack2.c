/* #pragma pack as clang reads it (1.6.214): its arguments through macros, a push of a name and the pop of it, a pop with a number, and each line that is ignored, with its word */
#define N 2
#define P push
#define ALL push, 1
#pragma pack(N)
struct A { char c; int x; }; _Static_assert(sizeof(struct A) == 6, "");
#pragma pack(P, 1)
struct B { char c; int x; }; _Static_assert(sizeof(struct B) == 5, "");
#pragma pack(pop)
struct C { char c; int x; }; _Static_assert(sizeof(struct C) == 6, "");
#pragma pack(ALL)
struct D { char c; int x; }; _Static_assert(sizeof(struct D) == 5, "");
#pragma pack(pop) x
struct E { char c; int x; }; _Static_assert(sizeof(struct E) == 5, "");
#pragma pack(pop)
struct F { char c; int x; }; _Static_assert(sizeof(struct F) == 6, "");
#pragma pack(push, 5)
struct G { char c; int x; }; _Static_assert(sizeof(struct G) == 6, "");
#pragma pack(0x4)
struct H { char c; int x; }; _Static_assert(sizeof(struct H) == 8, "");
#pragma pack(0)
struct I { char c; double x; }; _Static_assert(sizeof(struct I) == 16, "");
#pragma pack(push, lab, 2)
#pragma pack(push, 1)
#pragma pack(pop, lab)
struct J { char c; double x; }; _Static_assert(sizeof(struct J) == 16, "");
#pragma pack(push, 2)
#pragma pack(pop, 1)
struct K { char c; double x; }; _Static_assert(sizeof(struct K) == 9, "");
#pragma pack(2) /* c */
struct M { char c; double x; }; _Static_assert(sizeof(struct M) == 10, "");
_Pragma("pack(1)")
struct O { char c; double x; }; _Static_assert(sizeof(struct O) == 9, "");
_Pragma("pack(7)")
#pragma pack(1u)
#pragma pack('a')
#pragma pack(4L)
struct Q { char c; double x; }; _Static_assert(sizeof(struct Q) == 12, "");
#pragma pack()
#pragma pack(3)
#pragma pack(16)
#pragma pack(0)
#pragma pack(foo)
#pragma pack(push, 5)
#pragma pack(pop
#pragma pack
#pragma pack 4
#pragma pack(4) x
#pragma pack(push, "a")
#pragma pack(push, lab, 4)
#pragma pack(pop, lab)
#pragma pack(push, lab, q)
#pragma pack()
#pragma pack(-1)
#pragma pack(32)
#pragma pack(1.5)
#pragma pack(push,)
#pragma pack(pop, 3)
#pragma pack(0x4)
#pragma pack(4, 5)
#pragma pack()
#pragma pack(pop, lab, 4)
#pragma pack(push, lab, 4)
#pragma pack(pop, lab, 2)
#pragma pack(pop, nolab)
#pragma pack(push, 0)
#pragma pack(show)
#pragma pack(pop)
#pragma pack(show, 4)
#pragma pack(show) x
#pragma pack(push 4)
#pragma pack(push, 1, 2)
#pragma pack(pop, lab, )
#pragma pack(int)
#pragma pack(push, int)
#pragma pack(push, int, 4)
#pragma pack(pop)
#pragma pack(pop)
