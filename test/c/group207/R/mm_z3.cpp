int main() { auto l = [](auto x) { return x; }; char c{l(3)}; return c - 3; }
