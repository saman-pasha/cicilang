typedef unsigned int uint;
const int *w = U"a";
int *w2 = U"ab";
const unsigned *w3 = L"abc";
unsigned char *u = "abc";
void f(const int *); 
const int *g(void) { f(U"x"); return U"yz"; }
int main(void) { const int *l; l = U"q"; const unsigned char *k = "k"; (void)k; return l == 0; }
