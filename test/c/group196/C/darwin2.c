// 1.6.214: a section that Mach-O refuses, protected visibility, weak_import on a Darwin target
__attribute__((section("__TEXT,__x"))) int a(void) { return 1; }
__attribute__((section(".x"))) int b(void) { return 1; }
__attribute__((visibility("protected"))) int c(void) { return 1; }
__thread int t; _Thread_local int u = 3; __attribute__((tls_model("initial-exec"))) __thread int m;
int __attribute__((constructor)) d(void) { return 1; }
int e(void) __attribute__((weak_import)); int e2(void) __attribute__((weak));
int main(void) { if (e) return e(); return e2 ? 1 : 0; }
long double ld = 1.0L;
