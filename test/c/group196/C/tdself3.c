// 1.6.214: a typedef declared again over itself as another type ends in its error, never in an endless look (clang names 'I *' (aka 'int *'))
typedef int I;
typedef I *I;
int main(void) { return 0; }
