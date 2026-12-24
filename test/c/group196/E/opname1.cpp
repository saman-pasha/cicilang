extern "C" int printf(const char *, ...);
namespace b { struct K {}; int operator+(K, K) { return 5; } } struct S { int v; int operator*(int k) const { return v * k; } int m() { return operator*(3) + operator+(*this, *this); } friend int operator+(S a, S b); };
int operator+(S a, S b) { return a.v + b.v; } int operator-(S a) { return -a.v; }
int main() { b::K k; S s{1}; printf("%d %d %d %d %d %d\n", b::operator+(k, k), operator+(s, s), operator+(k, k), ::operator+(s, s), operator-(s), s.m()); }
