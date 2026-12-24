struct A { int a; }; struct B : A { int b; }; union U { int x; };
void ff(int); void gg(int) noexcept;
int main() {
  const A *ca = 0; const B *cb = 0; const void *cv = 0; volatile int *vi = 0; U *u = 0; A *a = 0; int i = 5; const int ci = 0; char str[2]; A oa; int *ip = 0;
  A *r1 = static_cast<A *>(ca);
  A *r2 = static_cast<A *>(cb);
  void *r3 = static_cast<void *>(cv);
  const int *r4 = static_cast<const int *>(vi);
  U *r5 = static_cast<U *>(a);
  int *r6 = static_cast<int *>(i);
  int *r7 = static_cast<int *>(ci);
  int *r8 = static_cast<int *>(false);
  int *r9 = static_cast<int *>(1 - 1);
  int *r10 = static_cast<int *>(oa);
  void (*r11)(int) noexcept = static_cast<void (*)(int) noexcept>(ff);
  void (*r12)(int) = static_cast<void (*)(int)>(gg);
  int *r13 = static_cast<int *>(a);
  A *r14 = static_cast<A *>(ip);
  int (*r15)[2] = static_cast<int (*)[2]>(ip);
  int *const r16 = static_cast<int *const>(ip);
  int *r17 = static_cast<int *>(NULL);
  int *r18 = static_cast<int *>(__null);
  int *r19 = static_cast<int *>('\0');
  int *r20 = static_cast<int *>(0.0);
  int *r21 = static_cast<int *>(main);
}
