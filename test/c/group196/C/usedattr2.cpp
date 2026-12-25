// ... a member function defined in its class, a static object, a template's instance (1.6.214)
extern "C" int printf(const char *, ...); struct S { int k; [[gnu::used]] int m() { return k + 5; } __attribute__((used)) static int s() { return 7; } }; [[gnu::used]] static int obj = 9; template <class T> __attribute__((used)) T tf(T t) { return t + 1; } template int tf<int>(int);
extern "C" { int callm(S *); int calls(); int callt(int); extern int seen; }
__asm__(".text\n.globl callm\ncallm:\n jmp _ZN1S1mEv\n.globl calls\ncalls:\n jmp _ZN1S1sEv\n.globl callt\ncallt:\n jmp _Z2tfIiET_S0_\n");
int main() { S s{1}; printf("%d %d %d\n", callm(&s), calls(), callt(3)); }
