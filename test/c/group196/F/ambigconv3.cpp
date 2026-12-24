struct X { int v; X(int x) : v(x) {} };
struct Y { int v; Y(long x) : v(x) {} };
struct D : X { using X::X; };
struct Z { explicit Z(int); };
struct W { int g(const X &) { return 1; } int g(const Y &) { return 2; } };
int f(const X &, int) { return 1; }
int f(const Y &, long) { return 2; }
int h(const X &, long) { return 1; }
int h(const Y &, int) { return 2; }
int main() { f(3, 4); W w; w.g(3); h(1, 2); return 0; }
