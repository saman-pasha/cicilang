template <class T> struct w { T t; void go() { println("{}", t); } };
int main() { w<int> x{3}; return 0; }
