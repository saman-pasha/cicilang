int main() { auto l = [](auto... x) { return (x + ...); }; char c{l(1, 2)}; return c - 3; }
