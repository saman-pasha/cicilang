// ... and over a function (1.6.214)
int cmp(const void *a, const void *b) { return a < b; }
void sort(void *, int, int (*)(const void *, const void *));
void f(int *v) { sort(v, 3, -cmp); sort(v, 3, ~cmp); sort(-v, 3, cmp); -cmp; }
