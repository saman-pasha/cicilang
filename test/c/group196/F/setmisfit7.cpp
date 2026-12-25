int g(int); int g(long); typedef double (*FP)(int);
int main() { int (*p)(long) = g; bool b = p != &g; }
