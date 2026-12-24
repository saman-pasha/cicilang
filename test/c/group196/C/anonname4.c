int f(void) { int anon = 1.5; anon(); return anon.x; } struct anon; struct anon v; int anon2; char *g(int anon) { return anon; }
