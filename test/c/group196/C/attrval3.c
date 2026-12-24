int f17(int a) __attribute__((tls_model(ONE)));
int f18 __attribute__((tls_model(1)));
void f19(int a __attribute__((tls_model(1)))); 
struct S { int m __attribute__((tls_model("x"))); }; 
__thread int t1 __attribute__((cold)), *t2 __attribute__((tls_model("x"), section(1)));
static _Thread_local int t3 __attribute__((noinline)); extern __thread int t4 __attribute__((tls_model("y")));
_Thread_local int t5 __attribute__((weak)), t6 __attribute__((common));
