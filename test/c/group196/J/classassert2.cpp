// 1.6.214: the static assertions of class templates' instances, where a complete type is asked and not where a pointer or a reference names one
template <class T> struct B { static_assert(sizeof(T) == 1, "one"); T t; int f(); };
template <class T> struct C { B<T> b; int k; };
B<long> *p;
int a() { return p->t; }
C<int> *q;
int b() { return q->k; }
B<short> &r();
int c() { return r().f(); }
B<double> *u;
int d(B<float> *x, C<double> &y) { return 0; }
int e() { return sizeof(B<char>) + sizeof(B<float>); }
B<char> bc;
