int main() { constexpr auto l = [](int a) { return a; }; char c{l(3)}; int a[l(2)]; return c - 3 + sizeof(a) / 4 - 2; }
