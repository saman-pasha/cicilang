struct Y { int &r; };
struct Q { int a; Y y; };
struct O { Q q; int z; };
struct X { X() = delete; X(int) {} };
struct Z { int a; X x; };
struct V { Z z; };
void a() { Y v{}; }
void b() { Q v{1}; }
void c() { Y v[3] = {}; }
void d() { O v{}; }
void e() { Z v{1}; }
void f() { V v{}; }
Y g() { return {}; }
O k{};
Q *h() { return new Q{1}; }
int main() { return 0; }
