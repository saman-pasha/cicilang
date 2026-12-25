int main() { auto l = [](int a) { return a; }; char c{l(3)}; return c - 3; }
