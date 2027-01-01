#include <cstdlib>
#include <cstring>
#include <new>
struct msg { own char *body; int prio; };
int main() { own msg *m = new (std::nothrow) msg{strdup("a"), 1}; if (!m) return 1; m->body = strdup("b"); free(m->body); delete m; return 0; }
