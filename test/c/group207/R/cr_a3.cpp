namespace a {
struct R { int &r; };
int g; 
int f() {
 int loc = 1; static int st;
 constexpr R r{loc};
 constexpr R q{g};
 constexpr R w{st};
 constexpr int &z = loc;
 constexpr int *p = &loc; return r.r; }
}
namespace b {
struct R { const int *r; int k; }; 
int f() {
 int loc = 1;
 constexpr R r{&loc, 1};
 constexpr R q = {nullptr, 2}; return *r.r; }
}
struct R { int &r; };
int f(int p) { constexpr R r{p}; const R s{p}; return s.r; } struct T { R r; int k; }; 
int main() {
 int loc = 1;
 constexpr T t{{loc}, 2};
 constexpr R a[1] = {{loc}}; return f(1); }
