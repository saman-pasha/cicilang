/* a struct parameter holds the caller's borrow: the other one is not within the tie (1.6.236) */
struct L { const char *n; int k; };
struct L f(struct L l, struct L m) tie l { struct L r = m; r.k = l.k; return r; }
int main(void) { return 0; }
