#include <memory>
#include <cstdio>
extern "C" int puts(const char *);
struct B1 { virtual ~B1() { puts("~B"); } }; struct D1 : B1 { int k1 = 3; ~D1() override { puts("~D"); } }; struct Del1 { const char *n1; void operator()(B1 *p1) const { puts(n1); delete p1; } }; struct Arr1 { void operator()(int *p1) const { delete[] p1; } };
static void fd1(D1 *p1) { delete p1; } struct Nop1 { void operator()(int *) const {} };
int go1() { std::unique_ptr<B1, Del1> a1(new D1, Del1{"del"}); std::unique_ptr<int[], Arr1> b1(new int[3]{1, 2, 3}); std::unique_ptr<D1, void (*)(D1 *)> c1(new D1, fd1); int x1 = 4; std::unique_ptr<int, Nop1> n1(&x1); std::shared_ptr<D1> s1(new D1, fd1); std::shared_ptr<int> t1(&x1, Nop1{}); printf("%d %d %d %d\n", b1[1], c1->k1, *n1, *t1); a1.reset(); puts("-"); return 0; }
struct FC2 { void operator()(std::FILE* f2) const noexcept { if (!f2) return; std::fclose(f2); } };
int go2() { std::unique_ptr<std::FILE, FC2> f2(std::tmpfile()); std::fputs("x", f2.get()); puts("ok"); return 0; }
struct FC3 { void operator()(std::FILE* f3) const noexcept { if (f3 != nullptr) { std::fclose(f3); } } };
int go3() { std::unique_ptr<std::FILE, FC3> f3(std::tmpfile()); std::fputs("x", f3.get()); puts("ok"); return 0; }
struct FC4 { bool mine4; void operator()(std::FILE* f4) const noexcept { if (mine4) { std::fclose(f4); } } };
int go4() { std::unique_ptr<std::FILE, FC4> f4(std::tmpfile(), FC4{true}); std::fputs("x", f4.get()); puts("ok"); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
}
