struct S { int a; S(int); S(const S &); }; int g(int);
void u(int i, int *pi, S s) {
  (void) reinterpret_cast<const int &>(5);
  (void) reinterpret_cast<int &&>(5);
  (void) reinterpret_cast<long &>(i);
  (void) reinterpret_cast<long>(g);
  (void) reinterpret_cast<int (*)(long)>(g);
  (void) reinterpret_cast<int (&)(long)>(g);
  (void) reinterpret_cast<S *>(pi);
  (void) reinterpret_cast<int>(s);
  (void) reinterpret_cast<S>(i);
  (void) reinterpret_cast<int S::*>(i);
  (void) reinterpret_cast<int *>(pi + 1);
  (void) reinterpret_cast<void>(i);
  (void) reinterpret_cast<int[3]>(pi);
  (void) reinterpret_cast<int *>(true);
  (void) reinterpret_cast<int *>(0);
  (void) reinterpret_cast<char *>("abc");
  (void) reinterpret_cast<long>("abc");
}
