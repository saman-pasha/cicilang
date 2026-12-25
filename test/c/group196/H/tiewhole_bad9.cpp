#include <cstdio>
#include <cstdlib>
#include <cstring>
struct buf { own char *d; char *e tie d; void set(const char *s) noexcept { free(d); d = strdup(s); } void show() const noexcept { if (e) puts(e); } };
int main() { buf b = {strdup("a"), nullptr}; b.e = b.d; b.set("b"); b.show(); free(b.d); return 0; }
