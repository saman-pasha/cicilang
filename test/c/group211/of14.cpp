extern "C" int printf(const char *, ...);
enum { A = 100 };
namespace N { struct A { }; }
int main() {
  enum { A = 1 };
  { using T = N::A; printf("%d\n", A); }
}
