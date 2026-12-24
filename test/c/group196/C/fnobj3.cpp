int ob; int f(int); void take(int (*)(int)); struct S { void m(int *p); }; template <class T> T id(T t) { return t; }
int main() { int (*p)(int) = &ob; p = &ob; take(&ob); S s; s.m(f); int **q = &p; int *r = id(f); (void)static_cast<int *>(f); }
