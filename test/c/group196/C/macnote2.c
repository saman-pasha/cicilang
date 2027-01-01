#define W(x) x
#define ID(x) x
#define BAD 300
W(char c = 300;)
W(char d = BAD;)
ID(W(char e = 300;))
W(const const int z = 1;)
int main(void) { W(int u; return u == 1 ? 1 : (1 == 1, 2);) }
W(int f(void) { })
W(int g(void) { return 1/0; })
