int g(int); int g(long);
int k = 4;
double (*p)(int) = g;
struct T { double (*f)(int) = g; }; T t;
int main() { double (*q)(int); q = g; }
