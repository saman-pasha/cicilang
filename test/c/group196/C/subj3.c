__attribute__((NSObject)) int a1, *a2;
typedef int *P1 __attribute__((NSObject));
typedef void *P2 __attribute__((NSObject)), P3 __attribute__((NSObject));
typedef struct S *P4 __attribute__((NSObject)), **P5 __attribute__((NSObject));
typedef union U *P6 __attribute__((NSObject)); typedef enum E { X } *P7 __attribute__((NSObject));
typedef P4 P8 __attribute__((NSObject));
typedef const struct S *P9 __attribute__((NSObject));
typedef void (*FP)(void) __attribute__((NSObject));
int g(int p __attribute__((NSObject)));
void h(void) { int l __attribute__((NSObject)); typedef int T2 __attribute__((NSObject)); static int s __attribute__((NSObject)); }
struct S { int a; } __attribute__((NSObject));
struct S3 { int a; } __attribute__((NSObject)) o;
struct __attribute__((NSObject)) S2 { int b : 3 __attribute__((NSObject)); };
int k(void) __attribute__((NSObject(1)));
__attribute__((NSObject)) typedef int T5, *T6;
typedef struct S SV __attribute__((NSObject));
[[gnu::NSObject]] int aa; [[gnu::__used__]] extern int bb; typedef int TT [[gnu::NSObject]]; int ff(int p [[gnu::NSObject]]); 
struct [[gnu::NSObject]] SS { int a; }; int __attribute__((__NSObject__)) q;
