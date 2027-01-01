struct S { int v; int get() { return v; } };
template <class T> int f1(T t) { T c = t; return c.zz + 1; }
template <class T> int f2(T t) { auto c = t; int y = c.zz + 1; return y; }
template <class T> int f3(T t) { S s{}; int y = s.zz + t.v; return y; }
template <class T> int f4(T t) { typedef T U; const U u{}; int y = u.get() + 1; return y; }
template <class T> int f5(T t) { T a[2]; for (T &x : a) t.v += x.gett(); return t.v; }
template <class T> int f6(T t) { for (const T *p = &t; p; ) return p->get() + 1; return 0; }
template <class T> int f7(T t) { const S *q = 0; int k = q->get() + t.v; return k; }
int main() { S s{}; return f1(s) + f2(s) + f3(s) + f4(s) + f5(s) + f6(s) + f7(s); }
