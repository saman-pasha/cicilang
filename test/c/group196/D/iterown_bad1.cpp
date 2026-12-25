extern "C" int printf(const char *, ...); extern "C" void free(void *);
struct It { int *p; It(int *q) : p(q) {} int &operator*() const { return *p; } It &operator++() { ++p; return *this; } bool operator!=(const It &o) const { return p != o.p; } };
struct A { int e[3]; It begin() { return It(e); } It end() { return It(e + 3); } };
int main() { It i(nullptr); { A a{{1, 2, 3}}; i = a.begin(); } printf("%d\n", *i); }
