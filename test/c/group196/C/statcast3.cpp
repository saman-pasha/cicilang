struct A { int a; }; struct B : A { int b; }; struct C { int c; }; struct V : virtual A { }; struct Inc; class P : A { }; enum E { e0 }; enum class S { s0 };
typedef int I; typedef void F(int); void ff(int); 
int main() {
  const void *cv = 0; void *v = 0; const A *ca = 0; A *a = 0; B *b = 0; Inc *in = 0; V *vv = 0; P *p = 0; int i = 0; E e = e0; S s = S::s0; double d = 0; int arr[3];
  int *r1 = static_cast<int *>(cv);
  B *r2 = static_cast<B *>(ca);
  void *r3 = static_cast<void *>(ca);
  A *r4 = static_cast<A *>(in);
  Inc *r5 = static_cast<Inc *>(a);
  V *r6 = static_cast<V *>(a);
  int *r9 = static_cast<int *>(e);
  int *r10 = static_cast<int *>(s);
  int *r11 = static_cast<int *>(d);
  long *r12 = static_cast<long *>(arr);
  F *r13 = static_cast<F *>(ff);
  void (*r14)(long) = static_cast<void (*)(long)>(ff);
  void *r15 = static_cast<void *>(ff);
  void *r16 = static_cast<void *>(&ff);
  int **r17 = static_cast<int **>(v);
  int *const *r18 = static_cast<int *const *>(r17);
  const int **r19 = static_cast<const int **>(r17);
  B *r20 = static_cast<B *>(b);
  C *r21 = static_cast<C *>(static_cast<void *>(a));
  I *r22 = static_cast<I *>(arr);
  E *r23 = static_cast<E *>(&i);
  int *r24 = static_cast<int *>(&e);
  A *r25 = static_cast<A *>(this_is);
  bool r26 = static_cast<bool>(a);
}
