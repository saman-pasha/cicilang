#include <stdio.h>
__thread int t1 __attribute__((tls_model("initial-exec"))) = 5;
static __thread int t2 __attribute__((tls_model("local-exec"))) = 6;
extern __thread int t1; [[gnu::tls_model("local-exec")]] __thread int t3 = 7;
#ifdef __ELF__
__attribute__((section("sb"))) int b1 = 1; [[gnu::section("sb")]] int b2 = 2;
extern int __start_sb[], __stop_sb[];
#endif
int next(void) { static int c __attribute__((section("sb"))) = 10; return ++c; }
int main(void) { static __thread int t4 __attribute__((tls_model("local-exec"))) = 8;
#ifdef __ELF__
    printf("%d\n", (int)(__stop_sb - __start_sb));
#endif
    printf("%d %d %d %d %d\n", t1, t2, t3, t4, next()); return 0; }
