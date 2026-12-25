#include <cstdlib>
#include <cstring>
#include <new>
struct msg { own char *body; int prio; };
struct lst { own msg *m = new msg{strdup("a"), 1}; void set(const char *s) noexcept { if (m) free(m->body); delete m; m = new (std::nothrow) msg{strdup(s), 2}; } void bad() noexcept { delete m; delete m; m = nullptr; } ~lst() { if (m) free(m->body); delete m; } };
int main() { lst l; l.set("b"); return 0; }
