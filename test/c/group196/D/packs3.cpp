// C++26's pack indexing, in an expression and in a type
extern "C" int printf(const char *, ...);
template <class... Ts> auto first(Ts... ts) { return ts...[0]; } template <class... Ts> auto last(Ts... ts) { Ts...[sizeof...(Ts) - 1] x = ts...[sizeof...(ts) - 1]; return x; } template <int... N> constexpr int nth(int) { return N...[1] * 10; }
struct P3 { int a, b, c; }; int mul(int x, int y, int w) { return x * y * w; } template <class T> int apply3(T t) { auto [...xs] = t; return mul(xs...) + xs...[2]; }
int main() { printf("%d %.1f %d %d\n", first(4, 'c'), last(1, 'x', 2.5), nth<3, 5, 7>(0), apply3(P3{ 1, 2, 3 })); return 0; }
