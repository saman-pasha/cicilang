#include <typeinfo>
struct V { int a; void g() { this->a = 1 @; } int h() { return this->a @; } V *s() { return this @; } };
int f(int x) { int *p = new int @; return 0; }
int f2(int x) { int *p; p = new int[3] @; return 0; }
int f3(int x) { int *p; p = new int(3) @; delete p @; return 0; }
int f4(int x) { int *p; delete[] p @; delete @; return 0; }
int f5(int x) { if (x) throw 1 @; return 0; }
int f6(int x) { x = static_cast<int>(x) @; return static_cast<int>(3.5) @; }
int f7(int x) { bool b = noexcept(x) @; return b; }
int f8(int x) { const char *p = typeid(x).name() @; V *v = new V @; V **w = new V*[3] @; return 0; }
int f9(int x) { throw @; return 0; }
int fa(int x) { int *p = nullptr @; bool b = true @; return static_cast<int> @ (3); }
int main() { return 0; }
