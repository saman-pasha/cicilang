enum { N = 8 };
const int k = 4;
int x __attribute__((aligned(N)));
int y __attribute__((aligned(sizeof(x) * 4)));
struct t { int a __attribute__((aligned(N))); };
int main(void){return (int)_Alignof(struct t);}
