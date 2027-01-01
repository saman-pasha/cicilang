/* the qualifiers of a return type, which do nothing (1.6.214; clang's -Wignored-qualifiers) */
#include <stddef.h>
const
int
a1(void);
static const int a2(void) { return 1; }
int const volatile a3(void);
int (*const a4(void))(int);
int *restrict a5(void);
const int (*a6)(void);
struct S { const int (*m)(void); const int n; };
typedef const int fn(void);
void a7(const int f(int), const int (*g)(void));
int a8(void) { const int (*lp)(void) = 0; const int ld(void); return lp != 0; }
const int *a9(void); const int (*a10(void))[3];
_Atomic(int) a11(void);
const _Atomic int a12(void);
const enum { E1 } a13(void); const float a14(void); volatile const int a15(void);
const int a16(void), a17(void), *a18(void);
const typeof(int) a20(void);
const void a21(void);
const size_t a22(void);
