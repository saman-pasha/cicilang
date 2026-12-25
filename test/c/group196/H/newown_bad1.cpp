#include <cstdlib>
#include <cstring>
struct msg { own char *body; int prio; };
int main() { own msg *m = new msg{strdup("a"), 1}; delete m; return 0; }
