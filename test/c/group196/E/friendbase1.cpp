// a hidden friend of a base, a class template's instance's too, is found through the derived class's object (1.6.219)
template <class D> struct Crtp { friend int sum(const D &a, const D &b) { return a.val() + b.val(); } }; struct Im : Crtp<Im> { int v; Im(int x) : v(x) {} int val() const { return v; } };
struct B { friend int two(const B &) { return 2; } }; struct V : virtual B { }; struct W : V { }; int main() { Im a(1), b(2); W w; V *p = &w; return sum(a, b) * 10 + two(w) + two(*p); }
