void cl(int *); int nofn; void c2(int); void c3(char *);
int main(void) { __attribute__((cold)) int q; int x __attribute__((cleanup(3))) = 1; int y __attribute__((cleanup(nofn))) = 1; int z __attribute__((cleanup(cl, cl))) = 1; int w __attribute__((cleanup(c2))) = 1; int v __attribute__((cleanup(c3))) = 1; return x; }
int g __attribute__((cleanup(cl)));
