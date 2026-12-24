void f(int p __attribute__((nomerge)), void (*q)(void) __attribute__((nomerge)), int __attribute__((nomerge)), int r[2] __attribute__((nomerge)));
void (*fp)(void) __attribute__((nomerge)); extern int e1 __attribute__((nomerge)); int *a1 __attribute__((nomerge)), a2[2] __attribute__((nomerge));
struct S { int m __attribute__((nomerge)); }; typedef int T __attribute__((nomerge)); int main(void) { static int s __attribute__((nomerge)); extern int x __attribute__((nomerge)); return 0; }
__attribute__((nomerge)) int b1, *b2, b3 __attribute__((cold));
int c1 __attribute__((amdgpu_kernel)), c2; __attribute__((amdgpu_kernel)) static int d1, d2; typedef int T2 __attribute__((device_kernel)); typedef int T3 __attribute__((amdgpu_kernel)), T4;
int v1 __attribute__((device_kernel(1)));
struct K { int n; int a[] __attribute__((counted_by())); }; int g() __attribute__((counted_by())); int h __attribute__((sized_by())); int h2 __attribute__((counted_by_or_null()));
