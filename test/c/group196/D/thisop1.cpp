extern "C" int printf(const char *, ...);
struct B { int v; bool operator==(this const B &a, const B &b) { return a.v == b.v; } B &operator+=(this B &s, int n) { s.v += n; return s; } int operator-(this B s) { return -s.v; } int operator[](this const B &s, int i) { return s.v + i; } int operator()(this B s, int a, int b) { return s.v + a + b; } B operator+(this B a, B b) { return B{ a.v + b.v }; } bool operator!(this B b) { return !b.v; } };
template <class T> struct C { T v; bool operator<(this const C &a, const C &b) { return a.v < b.v; } auto operator*(this auto s) { return s.v; } };
int main() { B a{ 1 }, b{ 2 }; a += 3; C<int> c{ 1 }, d{ 2 }; printf("%d %d %d %d %d %d %d %d\n", a == b, a.v, -a, a[2], a(1, 2), (a + b).v, !a, (c < d) + *d); return 0; }
