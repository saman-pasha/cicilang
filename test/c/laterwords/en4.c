int f(void);
enum { A = f() + (1, 2) };
int main(void) { return 0; }
