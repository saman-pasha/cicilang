namespace std { struct string { int size() const { return 1; } }; template <class T> struct vector { T x; int size() const { return 1; } void push_back(T) {} }; }



[[deprecated("f")]] int f(int); [[deprecated("size")]] int size; typedef int old_t [[deprecated]]; enum Color { red [[deprecated]], green };
enum class Tone { red, green }; namespace other { int f(int); typedef long old_t; enum { red = 9 }; struct Reg { [[deprecated]] int id; int name; }; int size(); }
struct A { int f(int x) { return x; } int size() const { return 1; } int old_t; int red; }; struct B { [[deprecated("B::run")]] void run(); void go(); static int cnt; }; struct C2 { void run(); void go(); int id; };
template <class old_t> old_t idt(old_t v) { old_t w = v; return w; }
template <int size> int ns() { return size; }
struct D3 : C2 { void t() { run(); go(); id = 1; } }; struct D4 { D4(int size, int f) : a(size), b(f) { a = size + f; } int a, b; };
int k(std::vector<int> v, std::string s, A a, A *p, C2 c, other::Reg r) {
  auto l = [&](int size, int red) { return size + red + a.f(1); };
  c.run(); c.id = 2; r.name = 1; a.old_t = 1; a.red = 2; p->old_t = a.f(3); 
  for (int size = 0; size < 3; ++size) { v.push_back(size); } int f = 2; { struct old_t { int z; } q{1}; f += q.z; }
  return l(1, 2) + (int)v.size() + (int)s.size() + a.size() + (int)Tone::red + other::f(1) + other::red + (int)sizeof(other::old_t) + ns<3>() + idt(4) + f + other::size() + green;
}
int main() { goto old_t; old_t: return 0; }
