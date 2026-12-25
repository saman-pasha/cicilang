/* ... nor is what is stored into the tied one (1.6.236) */
struct L { const char *n; int k; };
struct L f(struct L l, struct L m) tie l { l.n = m.n; return l; }
int main(void) { return 0; }
