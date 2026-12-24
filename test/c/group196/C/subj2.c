#define A __attribute__((cold))
typedef struct { int a; } T1 A; typedef enum { X } T2 A, *T3 A;
A typedef struct { int a; } T4; typedef struct S { int a; } *P4 __attribute__((NSObject));
static struct { int a; } o1 A; extern struct Q { int a; } o2 __attribute__((used));
void f(void) { static struct { int a; } o1 A; extern struct Q3 { int a; } o3 __attribute__((used)); typedef struct { int b; } T5 A; struct { struct { int c; } in A; int d; } o6 A; }
static inline A int g1(int a A) { return a; } inline int g2(int) __attribute__((alloc_size(1)));
struct R { int a; } r1 __attribute__((stdcall)), *r2 __attribute__((stdcall));
