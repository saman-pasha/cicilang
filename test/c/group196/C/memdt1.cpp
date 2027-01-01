// 1.6.214: a data member's decltype over the members before it, beside a global of the name
long x; double y; struct A { int x; decltype(x) a = 1; char y; decltype(y) b = 'a'; decltype(x + y) c = 2; short arr[3]; decltype(arr) d = { 1, 2, 3 }; }; template <class T> struct B { T x; decltype(x) a; }; struct C : A { decltype(x) z; };
int main() { A q; B<short> b; C c; typedef decltype(q.x) R; R r = 1; return r - 1 + sizeof(q.a) - 4 + sizeof(q.b) - 1 + sizeof(q.c) - 4 + sizeof(q.d) - 6 + sizeof(b.a) - 2 + sizeof(c.z) - 4; }
