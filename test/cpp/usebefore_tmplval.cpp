template <class T> int f(T t) { return t + gv; }
int gv = 1;
int main() { return f(1) - 2; }
