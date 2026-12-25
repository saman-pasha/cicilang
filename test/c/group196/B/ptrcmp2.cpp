// ... two functions' ordered in C++ (1.6.214)
bool b(void (*f)(), void (*g)(), int *p, void *v) { return f < g || f >= g || p < v || v == p || f == g; }
