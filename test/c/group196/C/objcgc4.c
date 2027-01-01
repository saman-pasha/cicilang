#undef __weak
#define __weak
__weak int a;
struct S { __weak void *p; };
int main(void) { return a; }
