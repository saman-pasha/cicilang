extern "C" int printf(const char *, ...); extern "C" void free(void *);
struct It { int *p; It(int *q) : p(q) {} int &operator*() const { return *p; } It &operator++() { ++p; return *this; } bool operator!=(const It &o) const { return p != o.p; } };
struct A { int e[3]; It begin() { return It(e); } It end() { return It(e + 3); } };
It bad() { A a{{1, 2, 3}}; return a.begin(); }
int main() { It i = bad(); printf("%d\n", *i); }
