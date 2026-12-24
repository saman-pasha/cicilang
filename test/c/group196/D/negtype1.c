// a type name's array of a negative size (1.6.196)
int k(void) { int n = sizeof(int[-1]); return n; }
int g(int (*p)[sizeof(int) - 8]) { return 0; }
#define B(e) sizeof(char[(e) ? 1 : -1])
int q = B(sizeof(int) == 4) + sizeof(char[1 - 2 * !(sizeof(long) == 8)]);
int main(void) { return (int)sizeof(int (*)[-2]) + (int)B(1 == 1); }
