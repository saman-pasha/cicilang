// boundkept.cpp -- what the rules of a member of its own record's type and of a file scope's bound keep (1.6.95): constant bounds
// of a const, a constexpr, an enumerator, a static member, a template's argument and sizeof; records that hold pointers and
// references to their own type, a static member of it, a nested record's member and a record of another that holds it
#include <cstdio>
const int n1 = 3;
constexpr int n2 = 4;
enum { N3 = 5 };
int a1[n1], a2[n2], a3[N3], a4[sizeof(int)];
struct S { static const int n = 2; int a[n]; };
template <int N> struct T { int a[N]; };
T<6> t6;
struct M { int v; M *next; static M inst; M &self() { return *this; } };
M M::inst = { 7, nullptr };
struct O { struct I { int x; } i; I j; };
struct A;
struct B { A *a; int k; };
struct A { B b; int z; };
union U { U *u; int i; };
int main() {
  S s; O o = { { 1 }, { 2 } }; A a = { { nullptr, 8 }, 9 }; U u; u.i = 10;
  M m = { 11, &M::inst };
  std::printf("%d %d %d %d %d %d\n", (int)(sizeof a1 / sizeof a1[0]), (int)(sizeof a2 / sizeof a2[0]), (int)(sizeof a3 / sizeof a3[0]), (int)(sizeof a4), (int)(sizeof s.a / sizeof s.a[0]), (int)(sizeof t6.a / sizeof t6.a[0]));
  std::printf("%d %d %d %d %d %d\n", m.next->v, m.self().v, o.i.x + o.j.x, a.b.k + a.z, u.i, (int)(sizeof(M) >= sizeof(int) + sizeof(void *)));
  return 0;
}
