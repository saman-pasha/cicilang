int printf(const char *, ...);
int main(void) { __typeof__(__builtin_thread_pointer()) p = 0; int *q = __builtin_thread_pointer(); printf("%d %d %d\n", (int)sizeof(p), p == 0, q != 0); return 0; }
