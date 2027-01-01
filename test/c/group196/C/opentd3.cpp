typedef int I3[]; using C3 = char[]; I3 a = {1, 2}; C3 b = "abc"; const I3 c = {1, 2, 3}; extern I3 e; I3 *pe = &e; void h(I3 p); static_assert(sizeof a == 8 && sizeof b == 4 && sizeof c == 12, "");
I3 bad;
int main() { I3 l = {1, 2, 3, 4}; C3 m{"ab"}; static I3 s = {5}; int (*pf)[4] = &l; I3 bad2; (void)m; (void)s; (void)pf; return sizeof l; }
struct S { static I3 q; static const I3 r; }; I3 S::q = {1, 2, 3}; template <class T> struct V { typedef T A[]; static int f() { A a = {1, 2, 3}; return sizeof a; } }; int k = V<int>::f(); static_assert(sizeof S::q == 12, "");
