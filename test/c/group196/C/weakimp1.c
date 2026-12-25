// 1.6.214: clang's weak_import on declarations and on definitions
int e(void) __attribute__((weak_import)); extern int v __attribute__((weak_import)); int d(void) __attribute__((weak_import)); int d(void) { return 1; } int w = 2; extern int w __attribute__((weak_import));
int main(void) { if (e) return e(); if (&v) return v; return d ? d() + w - 3 : 1; }
