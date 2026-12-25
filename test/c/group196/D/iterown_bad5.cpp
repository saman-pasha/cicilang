extern "C" int printf(const char *, ...);
struct Ct { int k; Ct(int x) : k(x) {} };
struct It { int *p; Ct c; int &operator*() const { return *p; } };
struct A { int e[3]; It begin() { return {e, 5}; } };
int main() { It i{nullptr, 1}; { A a{{1, 2, 3}}; i = a.begin(); printf("%d ", *i); } printf("%d\n", *i); }
