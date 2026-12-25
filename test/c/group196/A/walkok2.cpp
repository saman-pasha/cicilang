// ... more of C++'s valid text and more ends (1.6.218): a call in a for's first part, two lambdas in a list, `sizeof...(Ts)', `nullptr', `true' and `this' as a value's end,
// a template's unnamed class parameter, an asm's `:::', a function of `extern "C"', a qualified call, and a for's parentheses that no `;' parts
struct It { int i; bool operator==(It o) const; };
struct Arr { int data[3]; int n; It begin(); It end(); };
int f1(Arr w) { int s = 0; for (auto it = w.begin(); !(it == w.end()); it.i++) s += w.data[it.i]; return s }
int f2() { void (*fs[2])(int &) = {[](int &x) { x *= 3; }, [](int &x) { x -= 1; }}; (void)fs; return 0 }
template <class... Ts> int f3(Ts...) { return sizeof...(Ts) }
bool f4(int *p) { return p == nullptr }
bool f5() { return true }
struct S { int x; S *me() { return this } static int p(int); static int q; struct T { int a; }; };
template <class, int T> int f6() { return 1 }
template <typename, template <class> class T> int f7() { return 0 }
void f8() { __asm__ volatile("" ::: "memory"); int y; S::p(1) }
extern "C" int f9(int x) { return x * 2 }
int f10() { S::q = 3 }
int f11() { S::T t }
int f12(int s) { for () s++; return s; }
int f13(int s) { for (int i = f9(1)
  ; s; s--) s++; return s }
int main() { return f5() }
