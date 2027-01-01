// GCC's #pragma pack over C++'s classes (1.6.82): a class, a derived one, a polymorphic one and GCC's packed beside them
#include <cstdio>
#include <cstddef>
#pragma pack(push, 1)
class K { public: char c; int i; double d; int get() const { return i; } };
struct D : K { char e; int f; };
struct T { char c; int i; };
#pragma pack(4)
struct V { char c; double d; virtual ~V() {} };
#pragma pack(pop)
class __attribute__((packed)) P { public: char c; int i; double d; };
struct N { char c; int i; };
int main() {
  K k; k.c = 1; k.i = 42; k.d = 2.5; D d; d.i = 7; d.f = 9;
  std::printf("%zu %zu %zu %zu %zu %zu %zu %d %d %d\n", sizeof(K), sizeof(D), offsetof(D, f), sizeof(T), sizeof(V), sizeof(P), sizeof(N), k.get(), d.get(), d.f);
  return 0;
}
