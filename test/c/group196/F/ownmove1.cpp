#include <stdio.h>
#include <stdlib.h>
#include <string.h>
namespace std { template <class T> struct rr { typedef T type; }; template <class T> struct rr<T &> { typedef T type; }; template <class T> typename rr<T>::type &&move(T &&t) { return static_cast<typename rr<T>::type &&>(t); } }
class Name { own char *d; int n; public:
  Name(const char *s) : d(nullptr), n((int)strlen(s)) { d = (own char *)malloc(n + 1); memcpy(d, s, n + 1); }
  ~Name() { free(d); } int size() const { return n; } const char *c() const { return d; } };
struct Person { Name name; int age; };
int len(Person p) { return p.name.size() + p.age; }
int main() { Person p = {"ann", 30}; Person q = std::move(p); printf("%s %d\n", q.name.c(), q.age); return len(std::move(q)); }
